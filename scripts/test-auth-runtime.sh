#!/usr/bin/env bash
# Version-specific regression in an isolated kind namespace, never production.
# shellcheck disable=SC2016
set -Eeuo pipefail
umask 077

ROOT=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
# Keep the reviewed runtime and upgrade baseline explicit for each image.
[[ $# == 1 ]] || { echo "Expected one supported Typemill version" >&2; exit 1; }
VERSION=$1
CYANINE_VERSION=2.5.1
CYANINE_STOCK=v2.28.1
case "$VERSION" in
  2.28.2)
    PHP_EXPECTED=8.5.12
    BASELINE=typemill-2.4.1
    BASELINE_VERSION=2.28.1
    TARGET=sha256:5b794a65fde9109b79ffd87df821fe6ac99ff60cfa7906083e2d4bd255def11f
    CHILD=sha256:51ceb2ab362cf4acc03bb1486b4543d4ab5a644eb00b9b8887b47598006946ba
    ;;
  2.28.3)
    PHP_EXPECTED=8.5.13
    BASELINE=typemill-2.4.2
    BASELINE_VERSION=2.28.2
    TARGET=sha256:09fb12d4cb50e481ceb087886f04b39ce1028bbf7bd485a1e99657995a2ee7ba
    CHILD=sha256:6ce5de90910e9e9fa4f4bbeaa95f16aed11037b1924197494b7b3d9ac8f3d248
    ;;
  2.29.0)
    PHP_EXPECTED=8.5.13
    BASELINE=typemill-2.4.3
    BASELINE_VERSION=2.28.3
    TARGET=sha256:01c8223476b9c23017a4e38bdcdd5ed75d6d6086f31d16dc352477fc54a471e3
    CHILD=sha256:ee8d29373681a22a6bbce3f0f16f4fcfe3b145fd5c9e391bce71ec674dbec124
    CYANINE_VERSION=2.6.0
    CYANINE_STOCK=v2.29.0
    ;;
  2.29.2)
    PHP_EXPECTED=8.5.14
    BASELINE=typemill-2.5.0
    BASELINE_VERSION=2.29.0
    TARGET=sha256:766ec1afdbdda242f879861aeb94fdfd4ad39752eede29822886d15705e74c09
    CHILD=sha256:20e38bdfdd8bab41a4065d8738a7256ee0ea74f0c275e229a379d574a0ff3f9f
    CYANINE_VERSION=2.6.0
    CYANINE_STOCK=v2.29.0
    ;;
  *) echo "Unsupported Typemill version: $VERSION" >&2; exit 1 ;;
esac
CONTEXT=$(kubectl config current-context)
[[ "$CONTEXT" == kind-* ]] || { echo "Refusing non-kind context: $CONTEXT" >&2; exit 1; }
WORK=$(mktemp -d)
NS="typemill-v${VERSION//./}-$(openssl rand -hex 6)"
NS_UID=
RELEASE=
k() { kubectl --context "$CONTEXT" --namespace "$NS" --request-timeout=30s "$@"; }
h() { helm --kube-context "$CONTEXT" --namespace "$NS" "$@"; }
x() { k exec "deployment/$RELEASE" -c typemill -- "$@"; }
fail() { echo "FAIL: $*" >&2; exit 1; }

cleanup() {
  local result=$?
  trap - EXIT
  if [[ -n "$NS_UID" ]]; then
    if [[ $(k get namespace "$NS" -o jsonpath='{.metadata.uid}') != "$NS_UID" ]]; then
      echo "Refusing cleanup: namespace identity changed" >&2
      exit 1
    fi
    if [[ "$result" != 0 ]]; then
      k get pods,pvc -o wide || true
      k get events --sort-by=.lastTimestamp || true
      k logs "deployment/$RELEASE" -c cyanine-v226-security-migration --tail=50 || true
      k logs "deployment/$RELEASE" -c typemill --tail=50 || true
    fi
    k delete namespace "$NS" --wait=true --timeout=120s || result=1
  fi
  rm -rf -- "$WORK"
  exit "$result"
}
trap cleanup EXIT
trap 'exit 130' HUP INT TERM

theme_hashes() {
  x sh -ec 'cd /var/www/html/themes; find cyanine -type f -exec sha256sum {} \; | sort'
}
initialize_fixture() {
  # A site without settings correctly redirects every route to /tm/setup.
  # Seed only this disposable test site so HTTP checks exercise real templates,
  # not a successful setup redirect. No credentials or external services needed.
  x php -r '
    require "/var/www/html/system/vendor/autoload.php";
    $path = "/var/www/html/settings/settings.yaml";
    $settings = ["title" => "Typemill CI", "author" => "CI",
      "language" => "en", "theme" => "cyanine", "proxy" => false,
      "displayErrorDetails" => true];
    if (file_put_contents($path, Symfony\Component\Yaml\Yaml::dump($settings)) === false) { exit(1); }
    chown($path, 33);
    chgrp($path, 33);
  '
}
check_runtime() {
  x env TYPEMILL_CI_VERSION="$VERSION" TYPEMILL_CI_PHP_VERSION="$PHP_EXPECTED" php -r '
    require "/var/www/html/system/vendor/autoload.php";
    $v = Symfony\Component\Yaml\Yaml::parseFile("/var/www/html/system/typemill/settings/defaults.yaml")["version"];
    echo "Runtime: Typemill $v, PHP " . PHP_VERSION . "\n";
    if ($v !== getenv("TYPEMILL_CI_VERSION") || PHP_VERSION !== getenv("TYPEMILL_CI_PHP_VERSION")) { exit(1); }
    if (in_array($v, ["2.28.3", "2.29.0", "2.29.2"], true)) {
      foreach (["laravel/serializable-closure" => "v2.2.0",
        "phpmailer/phpmailer" => match ($v) {
          "2.29.2" => "v7.5.0", "2.29.0" => "v7.3.0", "2.28.3" => "v7.2.0"
        },
        "slim/psr7" => $v === "2.29.2" ? "1.9.0" : "1.8.1"] as $package => $expected) {
        $actual = Composer\InstalledVersions::getPrettyVersion($package);
        if ($actual !== $expected) { fwrite(STDERR, "Unexpected version for $package: $actual\n"); exit(1); }
      }
      echo "Updated Composer runtime dependencies verified\n";
    }
    if (hash_file("sha256", "/var/www/html/system/typemill/Models/Settings.php") !==
        "8c5530b58d44676fb03c609652d32cb9f7a641cbba9b4a0cf385a9fd2aafad4c") { exit(1); }
    if (hash_file("sha256", "/var/www/html/system/typemill/Models/User.php") !==
        "adce2bb0bf8a48a410b18a62aaf05b43cf5842374487c51b4a74c48e4baeec7d") { exit(1); }
    if (getenv("TYPEMILL_PROXY_DETECTION") !== "false") { exit(1); }
    foreach (["/tm/login", "/"] as $path) {
      $ch = curl_init("http://127.0.0.1" . $path);
      curl_setopt_array($ch, [CURLOPT_RETURNTRANSFER => true, CURLOPT_TIMEOUT => 15]);
      $body = curl_exec($ch);
      $status = curl_getinfo($ch, CURLINFO_HTTP_CODE);
      echo "$path: HTTP $status\n";
      if ($body === false || $status !== 200) {
        fwrite(STDERR, substr(strip_tags((string) $body), 0, 4000) . "\n");
        exit(1);
      }
      if (preg_match("/Fatal error|Uncaught .*Exception/", $body)) { exit(1); }
    }
    echo "Typemill $v, PHP " . PHP_VERSION . ", login/homepage and proxy default verified\n";
  '
  k get pods -l "app.kubernetes.io/instance=$RELEASE" -o json |
    jq -e --arg index "$TARGET" --arg child "$CHILD" '
      [.items[] | select(.metadata.deletionTimestamp == null and
        any(.spec.containers[]; .name == "typemill"))] | length == 1 and all(.[];
        .spec.containers[0].image == ("kixote/typemill@" + $index) and
        (.status.containerStatuses[0].imageID | endswith($index) or endswith($child)) and
        ([.status.initContainerStatuses[]?.state.terminated.exitCode] | all(. == 0)))
    ' >/dev/null
}
restart() {
  k rollout restart "deployment/$RELEASE"
  k rollout status "deployment/$RELEASE" --timeout=300s
  check_runtime
}

TEST_USERNAME=ciadmin
TEST_PASSWORD=$(openssl rand -hex 24)
auth_fixture() {
  k exec -i "deployment/$RELEASE" -c typemill -- sh -ec 'umask 077; cat > /tmp/typemill-v2282-auth.php' \
    <"$ROOT/scripts/fixtures/v2282-auth.php"
  jq -n --arg mode "$1" --arg username "$TEST_USERNAME" --arg password "$TEST_PASSWORD" \
    '{mode:$mode, username:$username, password:$password}' |
    k exec -i "deployment/$RELEASE" -c typemill -- env TYPEMILL_CI_AUTH_FIXTURE=1 php /tmp/typemill-v2282-auth.php
}
password_fingerprint() {
  x php -r '
    require "/var/www/html/system/vendor/autoload.php";
    $user = Symfony\Component\Yaml\Yaml::parseFile("/var/www/html/settings/users/ciadmin.yaml");
    if (!isset($user["password"]) || !is_string($user["password"])) { exit(1); }
    echo hash("sha256", $user["password"]);
  '
}
edited_files() {
  x sh -ec 'cd /var/www/html; sha256sum content/index.md themes/cyanine/index.twig media/files/markdown.png'
}

[[ $(helm show chart "$ROOT/charts/typemill" | awk '$1 == "appVersion:" {gsub(/"/, "", $2); print $2}') == "v$VERSION" ]] || fail "wrong target"
mkdir -p "$WORK/baseline"
git -C "$ROOT" archive "$BASELINE" charts/typemill | tar -x -C "$WORK/baseline"
NS_UID=$(k create namespace "$NS" -o jsonpath='{.metadata.uid}')
COMMON=(--set persistence.size=1Gi --set persistence.retain=false
  --set securityMigrations.cyanineV226.failOnModified=true
  --set 'nodeSelector.kubernetes\.io/arch=amd64' --wait --timeout=300s)

echo "Testing $BASELINE_VERSION -> $VERSION with persisted stock themes and strict migration"
RELEASE=upgrade
h install "$RELEASE" "$WORK/baseline/charts/typemill" --set fullnameOverride="$RELEASE" "${COMMON[@]}"
initialize_fixture
auth_fixture seed
PASSWORD_BEFORE=$(password_fingerprint)
CONFIG_BEFORE=$(x sha256sum /var/www/html/settings/settings.yaml)
PVC_UID=$(k get pvc "$RELEASE" -o jsonpath='{.metadata.uid}')
if [[ "$VERSION" == 2.29.* ]]; then
  x sh -ec '
    cd /var/www/html
    for path in content themes media; do mkdir "$path/empty-ci-directory"; done
    for path in content/index.md themes/cyanine/index.twig media/files/markdown.png; do test -s "$path"; done
    echo "<!-- retained content -->" >> content/index.md
    echo "{# retained theme #}" >> themes/cyanine/index.twig
    printf "retained media fixture" > media/files/markdown.png
  '
  EDITS_BEFORE=$(edited_files)
fi
BEFORE=$(theme_hashes)
x sh -ec 'for d in settings media cache plugins data content themes; do touch "/var/www/html/$d/.v2282-marker"; done'
h upgrade "$RELEASE" "$ROOT/charts/typemill" --reset-then-reuse-values --wait --timeout=300s
if [[ "$VERSION" == 2.29.* ]]; then
  [[ $(edited_files) == "$EDITS_BEFORE" ]] || fail "upgrade overwrote edited content, theme or media"
fi
check_runtime
auth_fixture login
restart
auth_fixture login
[[ $(password_fingerprint) == "$PASSWORD_BEFORE" ]] || fail "upgraded administrator password changed"
[[ $(k get pvc "$RELEASE" -o jsonpath='{.metadata.uid}') == "$PVC_UID" ]] || fail "PVC replaced"
[[ $(theme_hashes) == "$BEFORE" ]] || fail "persisted theme changed"
if [[ "$VERSION" == 2.29.* ]]; then
  [[ $(edited_files) == "$EDITS_BEFORE" ]] || fail "restart overwrote edited content, theme or media"
fi
[[ $(x sha256sum /var/www/html/settings/settings.yaml) == "$CONFIG_BEFORE" ]] || fail "persisted configuration changed"
x sh -ec 'for d in settings media cache plugins data content themes; do test -f "/var/www/html/$d/.v2282-marker"; done'
h test "$RELEASE" --logs --timeout=120s

echo "Testing real initial setup, administrator login and password persistence"
RELEASE=setup
h install "$RELEASE" "$ROOT/charts/typemill" --set fullnameOverride="$RELEASE" "${COMMON[@]}"
auth_fixture setup
PASSWORD_BEFORE=$(password_fingerprint)
check_runtime
restart
auth_fixture login
[[ $(password_fingerprint) == "$PASSWORD_BEFORE" ]] || fail "initial administrator password changed after restart"
h test "$RELEASE" --logs --timeout=120s

echo "Testing fresh Cyanine $CYANINE_VERSION and strict-mode restart"
RELEASE=fresh
h install "$RELEASE" "$ROOT/charts/typemill" --set fullnameOverride="$RELEASE" "${COMMON[@]}"
x env TYPEMILL_CI_CYANINE="$CYANINE_VERSION" php -r '
  require "/var/www/html/system/vendor/autoload.php";
  if (Symfony\Component\Yaml\Yaml::parseFile("/var/www/html/themes/cyanine/cyanine.yaml")["version"] !== getenv("TYPEMILL_CI_CYANINE")) { exit(1); }
  if (file_exists("/var/www/html/settings/settings.yaml")) { exit(1); }
  foreach (["/tm/login" => 302, "/tm/setup" => 200] as $path => $expected) {
    $ch = curl_init("http://127.0.0.1" . $path);
    curl_setopt_array($ch, [CURLOPT_RETURNTRANSFER => true, CURLOPT_TIMEOUT => 15]);
    if (curl_exec($ch) === false || curl_getinfo($ch, CURLINFO_HTTP_CODE) !== $expected) { exit(1); }
  }
  echo "Fresh setup wizard preserved; settings.yaml was not pre-created\n";
'
initialize_fixture
CONFIG_BEFORE=$(x sha256sum /var/www/html/settings/settings.yaml)
check_runtime
BEFORE=$(theme_hashes)
restart
[[ $(theme_hashes) == "$BEFORE" ]] || fail "new stock theme changed"
[[ $(x sha256sum /var/www/html/settings/settings.yaml) == "$CONFIG_BEFORE" ]] || fail "fresh configuration changed"
LOGS=$(k logs "deployment/$RELEASE" -c cyanine-v226-security-migration)
[[ $(printf '%s\n' "$LOGS" | grep -c 'matches reviewed v2.27.1 stock') == 2 ]] || fail "unchanged stock hashes not recognized"
[[ $(printf '%s\n' "$LOGS" | grep -Fc "matches reviewed $CYANINE_STOCK stock") == 1 ]] || fail "Cyanine $CYANINE_VERSION settings hash not recognized"
[[ "$LOGS" != *WARNING* ]] || fail "unexpected stock warning"
h test "$RELEASE" --logs --timeout=120s

echo "Testing saved theme settings and the inactive historical workaround"
x env TYPEMILL_CI_CYANINE="$CYANINE_VERSION" php -r '
  require "/var/www/html/system/vendor/autoload.php";
  $path = "/var/www/html/settings/settings.yaml";
  $settings = Symfony\Component\Yaml\Yaml::parseFile($path);
  $settings["themes"]["cyanine"] = ["landingpage" => true, "introPosition" => "1",
    "introTitle" => "Retained CI theme title"];
  if (getenv("TYPEMILL_CI_CYANINE") === "2.6.0") {
    $settings["themes"]["cyanine"]["backtotop"] = true;
    $settings["themes"]["cyanine"]["backtotopThreshold"] = "427";
  }
  file_put_contents($path, Symfony\Component\Yaml\Yaml::dump($settings, 5));
'
CONFIG_BEFORE=$(x sha256sum /var/www/html/settings/settings.yaml)
restart
[[ $(x sha256sum /var/www/html/settings/settings.yaml) == "$CONFIG_BEFORE" ]] || fail "custom theme configuration changed"
x env TYPEMILL_CI_CYANINE="$CYANINE_VERSION" php -r '
  $body = file_get_contents("http://127.0.0.1/");
  if (!str_contains($body, "Retained CI theme title")) { exit(1); }
  if (getenv("TYPEMILL_CI_CYANINE") === "2.6.0" && !str_contains($body, "data-threshold=\"427\"")) { exit(1); }
'
PATCH_SCRIPT="$ROOT/charts/typemill/files/cyanine-v2271-fallback.php"
k exec -i "deployment/$RELEASE" -c typemill -- php <"$PATCH_SCRIPT"
check_runtime
echo "Native v$VERSION Settings.php remains unchanged by the historical workaround"

# Execute the rendered migration against a modified test theme. All mutation is
# confined to this disposable namespace; the migration itself must not change it.
MIGRATION=$(k get deployment "$RELEASE" -o json | jq -r '.spec.template.spec.initContainers[0].command[2]' |
  sed 's|/work/themes|/var/www/html/themes|g')
for relative in home/landingpageNews.twig partials/posts.twig cyanine.yaml; do
  x sh -ec 'cp "/var/www/html/themes/cyanine/$1" /tmp/v2271-original; printf "\n# custom\n" >> "/var/www/html/themes/cyanine/$1"' sh "$relative"
  CUSTOM=$(theme_hashes)
  if x env TYPEMILL_FAIL_ON_MODIFIED=true sh -ec "$MIGRATION" >"$WORK/custom.log" 2>&1; then
    fail "strict migration accepted customized $relative"
  fi
  grep -q "preserving customized $relative" "$WORK/custom.log" || fail "wrong rejection reason"
  [[ $(theme_hashes) == "$CUSTOM" ]] || fail "custom file overwritten"
  x sh -ec 'cp /tmp/v2271-original "/var/www/html/themes/cyanine/$1"; chown 33:33 "/var/www/html/themes/cyanine/$1"' sh "$relative"
done
[[ $(theme_hashes) == "$BEFORE" ]] || fail "fixture restoration failed"
echo "Testing a fresh installation without persistence"
RELEASE=ephemeral
h install "$RELEASE" "$ROOT/charts/typemill" --set fullnameOverride="$RELEASE" \
  --set persistence.enabled=false "${COMMON[@]}"
x test ! -e /var/www/html/settings/settings.yaml
initialize_fixture
check_runtime
h test "$RELEASE" --logs --timeout=120s

echo "Testing the yq AI bootstrap and repeated startup"
RELEASE=ai-bootstrap
h install "$RELEASE" "$ROOT/charts/typemill" --set fullnameOverride="$RELEASE" \
  --set ai.enabled=true --set ai.adapter=openai-responses \
  --set ai.baseUrl=http://127.0.0.1:9/v1 --set ai.model=ci-no-provider-call \
  --set-string ai.temperature= --set ai.outputTokens=128000 \
  --set ai.timeoutSeconds=180 --set ai.reasoningEffort=low "${COMMON[@]}"
if [[ "$VERSION" == 2.29.* ]]; then
  x test ! -e /var/www/html/settings/settings.yaml
  x cmp /var/www/html/settings/public_key.pem /var/www/html/settings.default/public_key.pem
  auth_fixture setup
fi
x php -r '
  require "/var/www/html/system/vendor/autoload.php";
  $path = "/var/www/html/settings/settings.yaml";
  $settings = (new Typemill\Models\Settings())->loadSettings();
  foreach (["ai_adapter" => "openai-responses", "ai_base_url" => "http://127.0.0.1:9/v1",
    "ai_model" => "ci-no-provider-call", "aitemperature" => "", "aioutputtoken" => "128000",
    "aitimeout" => "180", "ai_reasoning_effort" => "low"] as $key => $value) {
    if (!array_key_exists($key, $settings) || $settings[$key] !== $value) {
      fwrite(STDERR, "Unexpected AI bootstrap value: $key\n"); exit(1);
    }
  }
  $secrets = Symfony\Component\Yaml\Yaml::parseFile("/var/www/html/settings/secrets.yaml") ?? [];
  foreach (["ai_api_key", "chatgptKey", "claudeKey"] as $key) {
    if (array_key_exists($key, $secrets)) { exit(1); }
  }
  $settings = Symfony\Component\Yaml\Yaml::parseFile($path);
  $settings["custom_bootstrap_marker"] = "preserve";
  if (file_put_contents($path, Symfony\Component\Yaml\Yaml::dump($settings)) === false) { exit(1); }
  chown($path, 33); chgrp($path, 33);
  echo "AI bootstrap settings and empty secrets verified\n";
'
check_runtime
ai_settings_state() {
  # The bootstrap may normalize YAML formatting; preserve the actual values.
  x php -r '
    require "/var/www/html/system/vendor/autoload.php";
    $settings = (new Typemill\Models\Settings())->loadSettings();
    ksort($settings);
    echo json_encode($settings, JSON_THROW_ON_ERROR);
  '
}
CONFIG_BEFORE=$(ai_settings_state)
restart
[[ $(ai_settings_state) == "$CONFIG_BEFORE" ]] || fail "repeated AI bootstrap changed stored settings"
if [[ "$VERSION" == 2.29.* ]]; then
  auth_fixture login
fi
h test "$RELEASE" --logs --timeout=120s

if [[ "$VERSION" == 2.29.* ]]; then
  echo "Testing recovery of a previously unconfigured AI-enabled claim"
  # Chart 2.5.0 already fixed setup. Reproduce the partial state with 2.4.3.
  mkdir -p "$WORK/ai-baseline"
  git -C "$ROOT" archive typemill-2.4.3 charts/typemill | tar -x -C "$WORK/ai-baseline"
  RELEASE=ai-upgrade
  h install "$RELEASE" "$WORK/ai-baseline/charts/typemill" --set fullnameOverride="$RELEASE" \
    --set ai.enabled=true --set ai.adapter=none "${COMMON[@]}"
  x test -s /var/www/html/settings/settings.yaml
  h upgrade "$RELEASE" "$ROOT/charts/typemill" --reset-then-reuse-values --wait --timeout=300s
  auth_fixture setup
  restart
  auth_fixture login
fi

echo "PASS: v$VERSION administrator password persistence, real setup/login, runtime, image, upgrade, PVC, seven paths, themes, unchanged settings, restart, strict custom-file rejection, ephemeral installation, AI bootstrap and Helm tests"
