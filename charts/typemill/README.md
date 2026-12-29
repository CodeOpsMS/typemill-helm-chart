# Typemill Helm Chart

[![Artifact Hub](https://img.shields.io/endpoint?url=https://artifacthub.io/badge/repository/typemill-helm-chart)](https://artifacthub.io/packages/helm/typemill-helm-chart/typemill)

A Helm chart for deploying [Typemill](https://typemill.net/) on Kubernetes — a lightweight
open-source flat-file CMS for creating websites and eBooks from Markdown.

## Introduction

Typemill is a flat-file CMS that stores content as Markdown files. It requires no database
and is ideal for documentation sites, knowledge bases, and eBook publishing. This chart
deploys Typemill using the official [`kixote/typemill`](https://hub.docker.com/r/kixote/typemill)
Docker image.

## Prerequisites

- Kubernetes >= 1.19
- Helm >= 3.8
- Linux/amd64 nodes for the upstream Typemill v2.29.2 image
- (Optional) An Ingress controller for external access
- (Optional) A StorageClass for persistent storage

## Installation

### Add the Helm repository

```bash
helm repo add typemill https://codeopsms.github.io/typemill-helm-chart/
helm repo update
```

### Minimal installation

```bash
helm install my-typemill typemill/typemill
```

### Installation with Ingress

```bash
helm install my-typemill typemill/typemill \
  --set ingress.enabled=true \
  --set ingress.className=nginx \
  --set "ingress.hosts[0].host=docs.example.com" \
  --set "ingress.hosts[0].paths[0].path=/" \
  --set "ingress.hosts[0].paths[0].pathType=Prefix"
```

### Installation with Ingress and TLS

```bash
helm install my-typemill typemill/typemill \
  --set ingress.enabled=true \
  --set ingress.className=nginx \
  --set "ingress.hosts[0].host=docs.example.com" \
  --set "ingress.hosts[0].paths[0].path=/" \
  --set "ingress.hosts[0].paths[0].pathType=Prefix" \
  --set "ingress.tls[0].secretName=typemill-tls" \
  --set "ingress.tls[0].hosts[0]=docs.example.com" \
  --set ingress.annotations."cert-manager\.io/cluster-issuer"=letsencrypt-prod
```

### Installation with custom values file

```bash
helm install my-typemill typemill/typemill -f my-values.yaml
```

## Configuration

The following table lists the configurable parameters of the Typemill chart and their default values.

### General

| Parameter | Description | Default |
|-----------|-------------|---------|
| `replicaCount` | Number of replicas; Typemill supports exactly one | `1` |
| `image.repository` | Container image repository | `kixote/typemill` |
| `image.pullPolicy` | Image pull policy | `IfNotPresent` |
| `image.tag` | Image tag (defaults to Chart appVersion) | `""` |
| `image.digest` | Immutable image digest; overrides tag when set | pinned; see `values.yaml` |
| `imagePullSecrets` | Image pull secrets | `[]` |
| `nameOverride` | Override chart name | `""` |
| `fullnameOverride` | Override full release name | `""` |

### Service Account

| Parameter | Description | Default |
|-----------|-------------|---------|
| `serviceAccount.create` | Create a ServiceAccount | `true` |
| `serviceAccount.annotations` | ServiceAccount annotations | `{}` |
| `serviceAccount.name` | ServiceAccount name | `""` |
| `serviceAccount.automountServiceAccountToken` | Auto-mount token | `false` |

### Pod Configuration

| Parameter | Description | Default |
|-----------|-------------|---------|
| `podAnnotations` | Pod annotations | `{}` |
| `podLabels` | Pod labels | `{}` |
| `podSecurityContext` | Pod security context | `{}` |
| `securityContext` | Container security context | `{}` |
| `terminationGracePeriodSeconds` | Termination grace period | `60` |
| `strategy.type` | Deployment strategy; only `Recreate` is supported | `Recreate` |

### Service

| Parameter | Description | Default |
|-----------|-------------|---------|
| `service.type` | Service type (`ClusterIP`, `NodePort`, or `LoadBalancer`) | `ClusterIP` |
| `service.port` | Service port | `80` |

### Ingress

| Parameter | Description | Default |
|-----------|-------------|---------|
| `ingress.enabled` | Enable ingress | `false` |
| `ingress.className` | Ingress class name | `""` |
| `ingress.annotations` | Ingress annotations | `{}` |
| `ingress.hosts` | Ingress hosts configuration | see values.yaml |
| `ingress.tls` | Ingress TLS configuration | `[]` |

### AI Configuration

| Parameter | Description | Default |
|-----------|-------------|---------|
| `ai.enabled` | Enable initial Typemill AI configuration bootstrap | `false` |
| `ai.adapter` | AI adapter (`openai`, `openai-responses`, `anthropic`, or `none`) | `openai` |
| `ai.baseUrl` | AI provider base URL; defaults to the adapter cloud endpoint when empty | `""` |
| `ai.model` | AI model name as expected by the provider; defaults to a provider-specific model when empty | `""` |
| `ai.providerName` | Provider name shown to Typemill users | `""` |
| `ai.providerTerms` | Provider terms URL shown to Typemill users; stays empty when unset | `""` |
| `ai.existingSecret` | Existing Secret containing the provider API key; optional for local providers | `""` |
| `ai.secretKeys.apiKey` | Secret key name for provider API key | `aiApiKey` |
| `ai.secretKeys.chatgptKey` | Deprecated legacy secret key name for OpenAI/ChatGPT API key | `chatgptKey` |
| `ai.secretKeys.claudeKey` | Deprecated legacy secret key name for Anthropic/Claude API key | `claudeKey` |
| `ai.service` | Deprecated legacy AI service value; use `ai.adapter` instead | `""` |
| `ai.chatgptModel` | Deprecated legacy ChatGPT/OpenAI model value; use `ai.model` instead | `gpt-4.1` |
| `ai.claudeModel` | Deprecated legacy Claude model value; use `ai.model` instead | `claude-sonnet-4-5` |
| `ai.temperature` | Quoted decimal from 0 to 1; `""` omits temperature from provider requests | `"0.7"` |
| `ai.outputTokens` | Output token limit: 2000, 4000, 6000, 8000, 10000, 12000, 16000, 20000, 32000, 64000, or 128000 | `4000` |
| `ai.timeoutSeconds` | AI provider request timeout in seconds | `120` |
| `ai.reasoningEffort` | Reasoning effort for compatible OpenAI-style models (`""`, `none`, `low`, `medium`, `high`) | `""` |
| `ai.initContainer.image.repository` | yq image used for YAML bootstrap | `mikefarah/yq` |
| `ai.initContainer.image.tag` | yq image tag | `4.55.1` |
| `ai.initContainer.image.digest` | Immutable yq image digest; overrides tag when set | pinned; see `values.yaml` |
| `ai.initContainer.securityContext` | Init container security context | `{"runAsGroup":0,"runAsUser":0}` |
| `ai.initContainer.resources` | Init container resource requests/limits | `{}` |

### Resources & Autoscaling

| Parameter | Description | Default |
|-----------|-------------|---------|
| `resources` | CPU/Memory resource requests/limits | `{}` |
| `autoscaling.enabled` | Deprecated and unsupported; must remain disabled | `false` |
| `autoscaling.minReplicas` | Minimum replicas | `1` |
| `autoscaling.maxReplicas` | Maximum replicas | `10` |
| `autoscaling.targetCPUUtilizationPercentage` | Target CPU utilization | `80` |

### Scheduling

| Parameter | Description | Default |
|-----------|-------------|---------|
| `nodeSelector` | Node selector constraints | `{}` |
| `tolerations` | Tolerations | `[]` |
| `affinity` | Affinity rules | `{}` |

### Security migrations

| Parameter | Description | Default |
|-----------|-------------|---------|
| `securityMigrations.cyanineV226.enabled` | Update unchanged persisted Cyanine v2.24.2/v2.25 files to the v2.26 security-fixed versions | `true` |
| `securityMigrations.cyanineV226.failOnModified` | Fail startup whenever affected files do not match verified stock hashes | `false` |
| `securityMigrations.cyanineV226.image.repository` | Dedicated v2.26 migration-source image repository | `kixote/typemill` |
| `securityMigrations.cyanineV226.image.tag` | Dedicated migration-source image tag | `v2.26.0` |
| `securityMigrations.cyanineV226.image.digest` | Immutable migration-source digest; overrides its tag | pinned; see `values.yaml` |
| `securityMigrations.cyanineV226.image.pullPolicy` | Migration-source image pull policy | `IfNotPresent` |
| `securityMigrations.cyanineV226.securityContext` | Cyanine migration init-container security context | hardened; see `values.yaml` |
| `securityMigrations.cyanineV226.resources` | Cyanine migration init-container resource requests/limits | `{}` |

### Compatibility workarounds

| Parameter | Description | Default |
|-----------|-------------|---------|
| `compatibility.cyanineV2271.enabled` | Hash-guarded correction for v2.27.1/v2.28.0 only; skipped for natively fixed v2.28.1 and later | `true` |

#### Image digest pinning

The default Typemill image is pinned to the verified v2.29.2 manifest digest. When `image.digest` is set, it takes precedence over `image.tag`. To use a custom tag, clear the digest explicitly:

```yaml
image:
  repository: kixote/typemill
  tag: v2.29.2
  digest: ""
```

The dedicated Cyanine migration source, AI bootstrap, and Helm connectivity test use the
same pattern via `securityMigrations.cyanineV226.image.digest`,
`ai.initContainer.image.digest`, and `tests.image.digest`. Every default container image
is pinned to a verified OCI index digest.

## Persistence

| Parameter | Description | Default |
|-----------|-------------|---------|
| `persistence.enabled` | Enable persistence | `true` |
| `persistence.storageClass` | Storage class | `""` |
| `persistence.accessMode` | Writable PVC access mode (`ReadWriteOnce` or `ReadWriteMany`) | `ReadWriteOnce` |
| `persistence.size` | PVC size | `5Gi` |
| `persistence.existingClaim` | Use existing PVC | `""` |
| `persistence.retain` | Retain a chart-managed PVC after Helm uninstall | `true` |
| `persistence.annotations` | Additional chart-managed PVC annotations | `{}` |

### Health Checks

| Parameter | Description | Default |
|-----------|-------------|---------|
| `livenessProbe.enabled` | Enable liveness probe | `true` |
| `livenessProbe.path` | Liveness probe path | `/tm/login` |
| `livenessProbe.initialDelaySeconds` | Initial delay | `15` |
| `livenessProbe.periodSeconds` | Check interval | `10` |
| `livenessProbe.timeoutSeconds` | Timeout per check | `5` |
| `livenessProbe.failureThreshold` | Failures before restart | `3` |
| `readinessProbe.enabled` | Enable readiness probe | `true` |
| `readinessProbe.path` | Readiness probe path | `/tm/login` |
| `readinessProbe.initialDelaySeconds` | Initial delay | `10` |
| `readinessProbe.periodSeconds` | Check interval | `5` |
| `readinessProbe.timeoutSeconds` | Timeout per check | `3` |
| `readinessProbe.failureThreshold` | Failures before marking unready | `3` |
| `startupProbe.enabled` | Enable startup probe | `true` |
| `startupProbe.path` | Startup probe path | `/tm/login` |
| `startupProbe.failureThreshold` | Failure threshold | `30` |
| `startupProbe.periodSeconds` | Check interval during startup | `5` |
| `startupProbe.timeoutSeconds` | Timeout per check | `3` |

### Helm Test

| Parameter | Description | Default |
|-----------|-------------|---------|
| `tests.enabled` | Enable the hardened Helm connectivity test | `true` |
| `tests.image.repository` | Connectivity test image repository | `busybox` |
| `tests.image.tag` | Connectivity test image tag | `1.38.0` |
| `tests.image.digest` | Immutable connectivity test image digest | pinned in `values.yaml` |
| `tests.image.pullPolicy` | Connectivity test pull policy | `IfNotPresent` |
| `tests.resources` | Connectivity test resource requests and limits | see values.yaml |

Run the test after installation or upgrade:

```bash
helm test my-typemill --logs
```

The completed test pod is retained so Helm can collect its logs. It is deleted
automatically before the next test run; delete it manually if no further test is planned.

### Typemill Configuration

| Parameter | Description | Default |
|-----------|-------------|---------|
| `typemill.timezone` | Container timezone | `"UTC"` |
| `typemill.proxyDetection` | Force upstream Docker reverse-proxy detection; false stops the image-level force but does not override persisted settings | `false` |
| `typemill.phpIniConfig` | PHP INI overrides (map of filename → content) | see values.yaml |
| `typemill.htaccess` | Custom .htaccess content | `""` |

> **Note:** Plugin and theme installation is done via the Typemill admin UI at `/tm/plugins`
> and `/tm/themes`. Ensure the `plugins/` and `themes/` directories are persisted via the PVC.

Typemill v2.26.1 enables reverse-proxy detection in its Docker image, but this chart
explicitly overrides that new default with `typemill.proxyDetection=false` so upgrades do
not unexpectedly begin trusting forwarded headers. A `proxy: true` value already persisted
in `settings/settings.yaml` remains active for backwards compatibility.

For an Ingress or another reverse proxy, set `typemill.proxyDetection=true` or enable proxy
mode in the admin UI, then configure the exact proxy source IPs under
**Settings → System → Trusted IPs for proxies**. Leaving the list empty trusts forwarded
headers from every source that can reach the pod. When Typemill is published below a
subpath, the proxy must also send `X-Forwarded-Prefix` with that path.

Typemill v2.26.1 accepts only exact IP literals in `trustedproxies`, separated by commas
without spaces; CIDRs, DNS names, and Kubernetes Service names are not supported. If the
Ingress source IPs are dynamic, provide a stable proxy source address or leave the list
empty only together with a NetworkPolicy that limits pod access to the Ingress controller
and a controller configuration that overwrites client-supplied forwarded headers.

Do not use correct-looking canonical URLs alone as proof that proxy detection works: a
persisted `fqdn` can make generated URLs appear correct while the request scheme is still
treated as HTTP. Verify the public login response sets
`__Secure-typemill-session; Secure; HttpOnly; SameSite=Lax`. A plain
`typemill-session` cookie without `Secure` means the immediate proxy source is not trusted;
session protection and `X-Forwarded-Prefix` handling are then ineffective. For an
HTTPS-only site, `session.cookie_secure = 1` in `typemill.phpIniConfig` can provide a
temporary cookie safeguard, but it does not repair host, port, or prefix detection and
must not be used for installations that still require direct HTTP access.

### Persistent directories and lifecycle

Typemill stores all data as flat files. The chart creates a single PVC with subPath mounts
for the following directories:

| Directory | Purpose |
|-----------|---------|
| `settings/` | Site configuration and user data |
| `media/` | Uploaded media files |
| `data/` | Navigation and plugin data |
| `cache/` | Template/content cache and generated export assets under `cache/generated/` |
| `plugins/` | Installed plugins |
| `content/` | Markdown content files |
| `themes/` | Installed themes |

Typemill uses mutable flat-file state and is supported only with one replica and the
`Recreate` deployment strategy. The chart rejects multiple replicas, autoscaling,
`RollingUpdate`, read-only persistence, and `ExternalName` Services.

Chart-managed PVCs are annotated with `helm.sh/resource-policy: keep` by default, so
`helm uninstall` does not delete site data. Set `persistence.retain=false` only when
automatic PVC deletion on uninstall is explicitly desired. Existing claims are never
created or deleted by this chart.

To use an existing PVC:

```yaml
persistence:
  enabled: true
  existingClaim: my-existing-pvc
```

### Typemill v2.26 Cyanine security migration

Typemill only initializes bundled themes when their persisted directories are empty.
Chart 2.2.0 therefore runs a hash-guarded init container during upgrades with persistence.
The verified old hashes cover the stock Cyanine files shipped with both Typemill v2.24.2
and v2.25.0, so direct upgrades from chart 2.0.0 are covered as well:

- five unchanged Cyanine v2.24.2/v2.25 stock files are replaced with the verified v2.26 versions;
- files already matching v2.26 or the reviewed v2.27.1/v2.28.0 stock hashes and the v2.28.1 `cyanine.yaml` hash at these paths
  are left unchanged, making the migration idempotent;
- missing or customized files are never overwritten;
- customized affected files produce a warning and require manual review against the
  [upstream v2.26 Cyanine security patch](https://github.com/typemill/typemill/commit/1cd145923f882b5f4ed1b6c3600240416a3e579c).

The migration source remains independently pinned to the v2.26.0 image even after later
application-image upgrades. Replacement files are hash-verified, written to a random
temporary file on the same PVC, and atomically moved into place. Symlinks and unsafe
directory paths are treated as custom content and preserved.

Atomically replaced stock files are created with mode `0644` and the UID/GID of the
migration container (`33:33` by default); inode-specific ACLs and extended attributes are
not retained. Review or override the migration security context when external storage
workflows depend on different file ownership.

Set `securityMigrations.cyanineV226.failOnModified=true` to block startup whenever an
affected file has a hash the chart cannot attest. A byte-identical reviewed stock file unblocks
automatically; an equivalently patched custom file still has a custom hash. After manually
reviewing such a file, either turn strict mode off or disable this migration explicitly.
Strict mode completes a read-only preflight of all five paths before replacing any file.
Inspect the result after upgrading:

```bash
kubectl logs deployment/my-typemill -c cyanine-v226-security-migration
```

Disable the migration only after applying and verifying equivalent theme fixes manually.
With `persistence.enabled=false`, the init container is not needed and is not rendered
because the application image supplies its bundled theme directly.

## Typemill AI Bootstrap

When `ai.enabled=true`, two init containers prepare the configuration on each pod start.
`ai-defaults` copies the selected application's defaults into a temporary volume.
`ai-config` uses yq to merge the adapter, URL, model, provider metadata, temperature,
token limit, timeout and reasoning effort into those defaults. This keeps the first
administrator setup available and makes the configured provider available immediately after setup.
For an initialized site, yq also merges these values into the persisted `settings/settings.yaml`.
It writes the provider key from `ai.existingSecret` to `settings/secrets.yaml`.

This requires `persistence.enabled=true`. API keys should not be stored directly in `values.yaml`; use `ai.existingSecret` when the provider requires a key. For local OpenAI-compatible providers such as Ollama or LM Studio, the Secret can be omitted.

> **Security note:** Typemill reads provider keys from `settings/secrets.yaml`, so the init container copies the selected API key from the Kubernetes Secret into the persisted PVC. Treat the PVC as secret-bearing storage and include it in your backup/encryption/access-control design.
> If `ai.existingSecret` is omitted or `ai.adapter=none`, the bootstrap removes `ai_api_key` and legacy `chatgptKey`/`claudeKey` entries from `settings/secrets.yaml`.

> **GitSync note:** The separately installed GitSync plugin stores its Git provider PAT in
> `settings/secrets.yaml` on the PVC and requires outbound HTTPS to the configured GitHub or
> GitLab API. Include that credential in the same backup, encryption, and access-control design.

> **Supply-chain note:** Enabling AI bootstrap pulls an additional `mikefarah/yq` init-container image. Its default is pinned by digest. When overriding `ai.initContainer.image.tag`, clear or replace `ai.initContainer.image.digest` explicitly.

> **Security context note:** The bootstrap init-container defaults to `runAsUser: 0` and `runAsGroup: 0` because many dynamically provisioned PVC subPath directories are root-owned on first mount. Override `ai.initContainer.securityContext` only if your storage class or pod security policy guarantees write access for another user.

Because the bootstrap runs on every pod start, Helm values remain authoritative for these selected AI settings. Manual changes to the same fields in the Typemill UI may be overwritten on restart while `ai.enabled=true`.

Legacy `ai.service`, `ai.chatgptModel`, `ai.claudeModel`, `ai.secretKeys.chatgptKey`, and `ai.secretKeys.claudeKey` values from chart versions before Typemill 2.23 are still accepted for upgrade compatibility. Prefer the new `ai.adapter`, `ai.baseUrl`, `ai.model`, and `ai.secretKeys.apiKey` values for new deployments.

Typemill v2.27 adds `ai.adapter=openai-responses` for providers that accept
`POST /responses`. The existing `openai` adapter continues to use `/chat/completions`.
Set `ai.baseUrl` to the API root, such as `https://api.openai.com/v1`, without either
endpoint suffix. Both adapters default to that base URL, model `gpt-4.1`, and display
name `OpenAI`; explicitly select a model supported by your provider. An explicit
`openai-responses` selection takes precedence over deprecated `ai.service` settings.

To let the provider choose its temperature, set `ai.temperature: ""` (or use
`--set-string ai.temperature=`). The bootstrap persists the empty string, and Typemill
omits the parameter from AI requests. The chart keeps `"0.7"` as its default so existing
deployments retain their behavior. Token limits above 12000 are opt-in and must be
supported by the selected model.

Example values for a Responses-compatible provider, using an existing Secret:

```yaml
ai:
  enabled: true
  adapter: openai-responses
  baseUrl: https://api.openai.com/v1
  model: gpt-4.1
  existingSecret: typemill-ai-secret
  temperature: ""
  outputTokens: 16000
```

Example for OpenAI:

```bash
kubectl create secret generic typemill-ai-secret \
  --from-literal=aiApiKey='YOUR_OPENAI_API_KEY'

helm upgrade --install my-typemill typemill/typemill \
  --set ai.enabled=true \
  --set ai.adapter=openai \
  --set ai.baseUrl=https://api.openai.com/v1 \
  --set ai.model=gpt-4.1 \
  --set ai.existingSecret=typemill-ai-secret
```

Example for Claude:

```bash
kubectl create secret generic typemill-ai-secret \
  --from-literal=aiApiKey='YOUR_ANTHROPIC_API_KEY'

helm upgrade --install my-typemill typemill/typemill \
  --set ai.enabled=true \
  --set ai.adapter=anthropic \
  --set ai.baseUrl=https://api.anthropic.com/v1 \
  --set ai.model=claude-sonnet-4-5 \
  --set ai.providerName=Anthropic \
  --set ai.providerTerms=https://www.anthropic.com/legal/consumer-terms \
  --set ai.existingSecret=typemill-ai-secret
```

Example for Ollama without an API key:

```bash
helm upgrade --install my-typemill typemill/typemill \
  --set ai.enabled=true \
  --set ai.adapter=openai \
  --set ai.baseUrl=http://ollama.default.svc.cluster.local:11434/v1 \
  --set ai.model=llama3 \
  --set ai.providerName=Ollama \
  --set ai.timeoutSeconds=180 \
  --set ai.providerTerms=
```

Set `ai.reasoningEffort` only when the selected provider and model explicitly
support that OpenAI-compatible parameter. Leave it empty for general-purpose
Ollama models.

When Typemill and Ollama run in the same Kubernetes cluster, use Ollama's internal
Service DNS name. Ollama does not need a public Ingress for this integration.

Each Typemill user still has to agree to the selected AI provider in the Kixote AI interface before using the feature.

## Upgrading

### Typemill v2.29.2 / Chart 2.5.2

With `ai.enabled=true`, the `ai-config` init container now uses
[`mikefarah/yq:4.55.1`](https://github.com/mikefarah/yq/releases/tag/v4.55.1)
pinned to the multi-architecture OCI index
`sha256:fa87b3ad7c976c0bed64906caf15d7038da29b47d70259a613aa7694de6dc71b`.
The Typemill image, first-run setup and merge rules for existing settings and
secrets are unchanged. With AI disabled, the chart does not run yq.

Follow the [upgrade commands](#upgrade-commands) to load the new defaults.
If you explicitly set `ai.initContainer.image.digest`, remove that override to
inherit the chart pin or update it for your chosen image. A nonempty digest
takes precedence over the tag.

### Typemill v2.29.2 / Chart 2.5.1

This release includes the security fixes from
[Typemill v2.29.1](https://github.com/typemill/typemill/releases/tag/v2.29.1)
and [v2.29.2](https://github.com/typemill/typemill/releases/tag/v2.29.2).
Password recovery links expire after one hour. Public API requests now respect
page restrictions. After upgrading, verify login and form submissions through
your reverse proxy.

The Linux/amd64 image includes PHP 8.5.14 and uses the same startup script as
v2.29.0. The chart keeps the empty-volume check for the new image to protect
edited files during restarts. If you explicitly set `image.digest`, update it to
`sha256:766ec1afdbdda242f879861aeb94fdfd4ad39752eede29822886d15705e74c09`
to use this release.

### Typemill v2.29.0 / Chart 2.5.0

**Check folder permissions before upgrading.** With `hiderestrictedpageslive`
enabled, access rules on folders also govern their child pages. Unauthorized
visitors receive HTTP 404 in the frontend and API. Update installed BetterSearch,
AskTheDocs and MCP plugins alongside Typemill. These plugins live on the site's
persistent volume and have their own update process. [Upstream release notes](https://typemill.net/news/typemill-2-29-0-second-brain-with-claude-and-typemill).

The chart pins `kixote/typemill` to
`sha256:01c8223476b9c23017a4e38bdcdd5ed75d6d6086f31d16dc352477fc54a471e3`
for Linux/amd64. It runs PHP 8.5.13 with Apache. The image includes fixes for
media permissions and password recovery. [Source comparison](https://github.com/typemill/typemill/compare/v2.28.3...v2.29.0).

Fresh sites receive Cyanine 2.6.0 with its optional back-to-top button.
An upgrade keeps the installed theme, including customizations. For the reviewed
image, the chart restricts the stock content, media and theme initialization to
empty volume roots. An empty folder anywhere inside an existing site is preserved.

With AI enabled, a fresh site can use `/tm/setup` and the configured provider in
the same pod. A claim left with only the previous chart's AI settings and an empty
or absent users directory can complete setup after upgrading. Existing accounts
and other site settings are preserved. [Validation details](../../docs/operations/typemill-v229-validation-2026-12-06.md).

### Typemill v2.28.3 / Chart 2.4.3

This security update pins Typemill v2.28.3 to
`sha256:09fb12d4cb50e481ceb087886f04b39ce1028bbf7bd485a1e99657995a2ee7ba`
(Linux/amd64, PHP 8.5.13/Apache). Upstream switched its Dockerfile from PHP
8.5.12 to the floating `php:8.5-apache-trixie` base to include the November 19 PHP
security fixes. The chart continues to pin the resulting image by digest, so a
later PHP patch requires a reviewed image update.

Upstream also updates Composer and npm dependencies, including PHPMailer 7.2.0,
Slim PSR-7 1.8.1 and Laravel Serializable Closure 2.2.0. The runtime regression
checks these installed PHP libraries, PHP 8.5.13 and the image identity alongside
real setup/login and an upgrade from chart 2.4.2 with an existing administrator.

Existing Helm values, port 80, all seven persistent paths, Cyanine 2.5.1, the
native password/theme fixes and the historical migration source remain
compatible. Back up the PVC and review explicit image pins before upgrading;
prefer `--reset-then-reuse-values` with Helm 3.14+. The password recovery FQDN
requirement and guidance for already missing password hashes below still apply.

See the [upstream release](https://github.com/typemill/typemill/releases/tag/v2.28.3),
[source comparison](https://github.com/typemill/typemill/compare/v2.28.2...v2.28.3)
and [validation report](../../docs/operations/typemill-v2283-validation-2026-11-29.md).

### Typemill v2.28.2 / Chart 2.4.2

This hotfix pins Typemill v2.28.2 to
`sha256:5b794a65fde9109b79ffd87df821fe6ac99ff60cfa7906083e2d4bd255def11f`
(Linux/amd64, PHP 8.5.12/Apache). It fixes deletion of the administrator password
hash during initial setup and protects stored passwords when user updates omit
the password field. Setup and plugin-authentication paths load the complete user
record before login.

The chart keeps the existing values, persistent paths, native application startup,
Cyanine 2.5.1 and the reviewed historical migration source. Existing users and
settings are preserved. The runtime regression exercises real HTTP setup and
fresh-session login, rejection of an incorrect password, an upgrade with an
existing account, and password-hash preservation across user updates and restart.

**Already missing password hashes are not reconstructed by an image upgrade.**
Restore affected accounts through a known-good backup or configured password
recovery. The FQDN requirement introduced in v2.28.1 still applies to password
recovery; review those upgrade notes below. Back up the PVC and review explicit
image pins before upgrading.

See the [upstream release](https://github.com/typemill/typemill/releases/tag/v2.28.2),
[source comparison](https://github.com/typemill/typemill/compare/v2.28.1...v2.28.2)
and [validation report](../../docs/operations/typemill-v2282-validation-2026-11-17.md).

### Typemill v2.28.1 / Chart 2.4.1

This security release pins Typemill v2.28.1 to
`sha256:45ec7f350014a09c44f2c49386420562593e6b97a2aaeb14115c17a588c1211d`
(Linux/amd64, PHP 8.5.12/Apache). Existing Helm values, ports and the seven
persistent directories remain compatible. Back up the PVC before upgrading and
review explicit image pins; prefer `--reset-then-reuse-values` with Helm 3.14+.

**Password recovery requires an explicit FQDN.** If `recoverpw` is enabled,
configure the canonical site URL, including scheme and any base path, under
**Settings → System → Developer → FQDN** (for example
`https://docs.example.com/basepath`). Do this before saving other settings.
Without a configured FQDN, recovery emails are suppressed and settings saves are
rejected while recovery is active. The chart does not infer this security-sensitive
application setting from an Ingress or overwrite saved configuration.

Upstream fixes media-restriction changes/deletions, folder access on read APIs,
password-reset URL poisoning, namespaced SVG attributes and unsafe theme Markdown.
API clients must handle the corrected authorization failures; the unused
`GET /api/v1/file` endpoint was removed. Review authored raw HTML in theme Markdown,
which is now rendered in safe mode. Existing uploaded SVG files are not rewritten
by the chart.

The native theme-settings fallback, setup auto-login and theme CSP lookup are fixed
upstream. The historical `compatibility.cyanineV2271.enabled` option is retained for
v2.27.1/v2.28.0 overrides, but the default v2.28.1 pod uses the original image startup
without a chart code-patching wrapper.

Fresh sites receive Cyanine 2.5.1. Existing persisted themes remain unchanged;
review and update customized themes separately. Project homepages now use the new
opt-in **Landingpage** checkbox in the `cyhome` metadata tab. The historical v2.26
security migration keeps its independently pinned source and additionally recognizes
the exact reviewed v2.28.1 `cyanine.yaml` hash so strict fresh-site restarts succeed.
Unknown customized files are still preserved and rejected when strict mode is enabled.

The previously prepared dependency refresh is included: yq 4.54.1 with its verified
OCI digest, helm-unittest 1.2.1, current Helm compatibility checks and the updated
release tooling. AI values and stored settings remain compatible; the real bootstrap
is tested with empty temperature, 128000 tokens and preserved custom settings after
restart.

See the [upstream release](https://github.com/typemill/typemill/releases/tag/v2.28.1),
[source comparison](https://github.com/typemill/typemill/compare/v2.28.0...v2.28.1)
and [validation report](../../docs/operations/typemill-v2281-validation-2026-11-05.md).

### Typemill v2.28.0 / Chart 2.4.0

The default image is now the stable Typemill v2.28.0 release, pinned to
`sha256:dc92861ac28b6507ebc3a449430e77da1127de06371f73a15a73d7408b2ced32`
(Linux/amd64, PHP 8.5.12/Apache). The chart retains the existing values and persistence
layout. Back up the PVC and use the upgrade commands below; an explicitly configured
`image.digest` must be updated separately.

Compared with v2.27.1, upstream adds folder-access checks to multilingual creation,
deletion and Kixote translation updates. Allowed folders now match complete URL
prefixes such as `de/news` instead of granting access to an entire first-level folder.
Review restricted-user workflows and handle authorization failures in API clients.
The stable release also includes the API, multilingual Cyanine and security changes
already introduced in the v2.27.1 snapshot. Themes and plugins installed on the PVC
are preserved; update them separately after reviewing customizations.

**The upstream missing-theme-settings bug is still present in v2.28.0.** Its
`Settings.php` and bundled Cyanine files are unchanged from v2.27.1. The existing
hash-guarded startup correction therefore also runs for exactly v2.28.0, retaining
the public option `compatibility.cyanineV2271.enabled`. The runtime version and both
file hashes remain checked; unknown custom code blocks startup instead of being
modified. The correction affects only the ephemeral application class, preserves
the setup wizard, and never writes PVC settings or themes. Disable the option only
for a reviewed custom image that already fixes the lookup. Other versions are skipped.

The historical Cyanine v2.26 migration keeps its original v2.26.0 source image and
recognizes the unchanged Cyanine 2.5.0 stock hashes on strict-mode restarts.
The BusyBox 1.38.0 test-image digest is refreshed to match its upstream tag rebuild;
the AI bootstrap image and proxy defaults remain unchanged.

See the [upstream release](https://github.com/typemill/typemill/releases/tag/v2.28.0),
[source comparison](https://github.com/typemill/typemill/compare/v2.27.1...v2.28.0)
and [validation report](../../docs/operations/typemill-v228-validation-2026-10-29.md).

### Typemill v2.27.1 / Chart 2.3.1

**PHP security issue fixed:** the default Docker image uses patched **PHP 8.5.12**
(`php:8.5.12-apache-trixie`). The image is pinned to its verified OCI index digest.
Existing Helm values remain compatible; ports, probes, seven persistent directories,
AI bootstrap and proxy defaults remain unchanged.

The chart includes a narrowly scoped startup workaround for the upstream fresh-site
HTTP 500: `Settings::addThemeSettings()` must load missing theme defaults through
`themesFolder`, not `themes`. Before the original server startup, the chart corrects
exactly this call in the **ephemeral** `system/typemill/Models/Settings.php`, checking
the actual application version and full original/result SHA-256 hashes. An already
corrected file is accepted; unknown v2.27.1 code blocks startup instead of being
overwritten. The original image entrypoint and initialization still run. The chart
does not create `settings.yaml`, bypass the setup wizard, or write themes/settings
on the PVC; existing saved theme settings remain authoritative. This also works
without persistence. The application layer must be writable, as already required
by the upstream startup script.

For custom v2.27.1 images that modify `Settings.php`, review the fix and explicitly
set `compatibility.cyanineV2271.enabled=false` if the image already handles it.
The wrapper is omitted for other declared application versions and also checks
the runtime version for digest overrides. Remove/review this temporary workaround
when upgrading Typemill. See the
[validation report](../../docs/operations/typemill-v2271-validation-2026-10-23.md).

Upstream explicitly describes this release as an unfinished v2.28 snapshot published
for the Docker PHP security patch, not solely a PHP rebuild. It also includes further
draft/metadata/media authorization fixes and multilingual Cyanine changes. Test your
plugins, themes and API clients before production rollout; back up the PVC first.

Cyanine is now 2.5.0 and moves page templates into `pages/`. Existing persisted
themes are preserved: upgrading the application does not install the new theme over
your current theme. Update themes separately after reviewing customizations; do not
mix individual new templates into the old layout. The historical v2.26 security
migration remains pinned to v2.26.0. It additionally recognizes three exact, reviewed
v2.27.1 stock hashes at its existing paths, preventing false custom-file warnings and
strict-mode restart failures on new installations. Unknown hashes still warn or block
according to `failOnModified`; this is not a full-theme integrity check.

See the [upstream release](https://github.com/typemill/typemill/releases/tag/v2.27.1)
and [source comparison](https://github.com/typemill/typemill/compare/v2.27.0...v2.27.1).
The existing backup, image-pin and proxy instructions below still apply.

### Typemill v2.27.0 / Chart 2.3.0

Back up the PVC before upgrading. This is an additive chart update from 2.2.0:
existing AI settings remain valid, and the default adapter, temperature, output-token
limit, proxy setting, ports, probes, and seven persistent paths remain unchanged.

- The pinned v2.27.0 image includes fixes for restricted-media path variants,
  public article/draft/metadata authorization, multilingual write permissions,
  and SVG sanitization. Symlink-based media downloads now return `404`; review
  intentional media aliases. API clients must handle the corrected `403`/`404`
  authorization responses. Existing uploaded SVGs are not automatically re-sanitized;
  review untrusted uploads already present on the PVC.
- `openai-responses`, an empty temperature, and the extended token options are now
  configurable through Helm. General-purpose Ollama configurations can continue
  using `openai`; switching adapters requires provider support for the chosen API.
- Dockerfile and startup script are unchanged from v2.26.2: PHP 8.5/Apache,
  Linux/amd64, port 80, and the existing initialization/ownership behavior remain.
  The image still sets `TYPEMILL_PROXY_DETECTION=true`; the chart continues to set
  it explicitly to `false` unless opted in. Persisted `proxy: true` still applies.
- Cyanine files did not change upstream between v2.26.2 and v2.27.0. Keep
  `securityMigrations.cyanineV226.image` pinned to its verified v2.26.0 source;
  updating that tag independently of its hashes/digest is not an application upgrade.
  Customized templates still require the manual security review documented below.
- Multilingual indexing, homepage language links, Kixote model selection and long-text
  rendering were improved upstream. The new Soloprint theme is installed separately
  through Typemill; the chart does not replace existing themes or plugins.

See the [v2.27.0 release notes](https://github.com/typemill/typemill/releases/tag/v2.27.0)
and [source comparison](https://github.com/typemill/typemill/compare/v2.26.2...v2.27.0).
The v2.26 notes below remain relevant when upgrading from older releases.

### Typemill v2.26.x upgrade classification

The v2.26 upgrade requires operator review, but the XSS fix, Cyanine migration, and proxy
change are not the same kind of breaking change:

| Area | Classification | What happens during the upgrade | Required action / failure mode |
|------|----------------|---------------------------------|--------------------------------|
| XSS fixes | Security update, not a Helm values/API break | The v2.26 application image contains the fixes. On a persisted Cyanine theme, the chart can update only files whose hashes match verified v2.24.2/v2.25 stock files. Customized or missing files are preserved. | Compare every preserved affected template with the [upstream XSS patch](https://github.com/typemill/typemill/commit/1cd145923f882b5f4ed1b6c3600240416a3e579c). With `failOnModified=false` the pod starts, but an unpatched custom file can leave the vulnerability present. |
| Cyanine migration | Persistent-state migration; conditionally startup-blocking | Before Typemill starts, the init container atomically replaces attested old stock files, leaves current files unchanged, and warns about custom state. Replaced files use mode `0644` and the migration UID/GID. | Back up the PVC and inspect the migration log. Keep `failOnModified=false` while reviewed custom files have non-stock hashes. Setting it to `true` deliberately blocks startup before any replacement if one affected path is not attested; with `Recreate`, the site then remains offline. |
| Proxy configuration | Runtime/configuration compatibility change | The upstream v2.26.1+ image enables proxy detection by default. Chart 2.2.0 neutralizes only that image default with `typemill.proxyDetection=false`; a persisted `proxy: true` setting still wins. Typemill accepts only exact IP literals in `trustedproxies`. | Configure the stable, immediate proxy source IPs and verify the public login cookie is `__Secure-typemill-session; Secure`. A wrong trust path can cause insecure cookies or broken subpath handling; an empty trust list permits forwarded-header spoofing from any source that can reach the pod unless NetworkPolicy provides equivalent isolation. |
| PHP runtime | Breaking plugin/runtime compatibility change | The upstream container moves from PHP 8.3 to PHP 8.5 and no longer supports PHP 8.1. Persisted plugins are not upgraded by the chart. | Syntax-check and functionally test every third-party plugin under PHP 8.5 before production rollout. Deprecation warnings do not necessarily stop startup, but removed or stricter PHP behavior can break a plugin at runtime. |
| Helm value reuse | Upgrade-command hazard, not an application break | Plain `--reuse-values` can retain the v2.25 image digest even though Helm records Chart 2.2.0. | Prefer `--reset-then-reuse-values` with Helm 3.14+, or `--reset-values` plus all intentional overrides, and verify the rendered v2.26.2 digest before rollout. |

In other words, this is not a blanket configuration-format break. It is an
**upgrade-action-required** release because persisted theme and proxy state can prevent
the security fixes from becoming effective even when the new pod itself starts normally.

Before every upgrade, back up the Typemill PVC or create a storage snapshot. Chart 2.2.0
updates Typemill to v2.26.2, including the v2.26.0 media-download authorization and XSS
fixes, the v2.26.1 date-sorting, reverse-proxy, SMTP-username, and PHP 8.5 fixes, and the
v2.26.2 creation of missing directories plus its corrected PHP 8.2 minimum check during
first-time setup.
The upstream container now runs PHP 8.5 and no longer supports PHP 8.1. The chart-managed
persistent paths do not change. Update custom Typemill images to PHP 8.2 or newer before
using them with this release, and verify all persisted third-party plugins for PHP 8.5
compatibility. Also verify routes generated from unconventional Markdown filenames without
numeric prefixes because upstream corrected their filename parsing. See the
[Typemill v2.26.0 release notes](https://github.com/typemill/typemill/releases/tag/v2.26.0)
and [Typemill v2.26.1 release notes](https://github.com/typemill/typemill/releases/tag/v2.26.1),
plus the [Typemill v2.26.2 release notes](https://github.com/typemill/typemill/releases/tag/v2.26.2),
for the complete application-level changes.

Typemill v2.26.2 creates missing setup directories recursively with mode `0755`. Its upstream
setup check can, however, treat an existing but non-writable directory as successfully
created. The chart requires the mounted PVC paths to be writable by the application; verify
storage ownership and permissions explicitly when reusing a partially initialized or
manually populated claim.

### Upgrade commands

Helm's `--reuse-values` mode can retain defaults from the previously installed chart,
including an old image digest. With Helm 3.14 or newer, prefer
`--reset-then-reuse-values` so that new chart defaults are loaded before explicitly
supplied release values are reapplied:

```bash
helm repo update
helm upgrade my-typemill typemill/typemill \
  --version 2.5.2 \
  --reset-then-reuse-values
```

With Helm 3.8 through 3.13, use `--reset-values` and explicitly reapply every custom
values file and command-line override instead:

```bash
helm repo update
helm upgrade my-typemill typemill/typemill \
  --version 2.5.2 \
  --reset-values \
  --values my-values.yaml
```

Review `helm get values my-typemill` first. If `image.digest` was explicitly configured,
replace it with the v2.29.2 digest or intentionally keep the custom pin.

Chart 2.0.0 is a major chart release because it makes previously unsafe or
unsupported configurations explicit: Typemill is restricted to one replica,
autoscaling is rejected, the deployment strategy is fixed to `Recreate`, and
the default application image is pinned by digest. Review custom values before
upgrading, especially `replicaCount`, `autoscaling`, `strategy`, `service.type`,
`persistence.accessMode`, and `image.*`.

When upgrading, the chart uses `strategy: Recreate` by default. This means:
1. The old pod is terminated
2. The new pod is started with the updated image

This ensures no two pods try to access the PVC simultaneously with `ReadWriteOnce` access mode.

When overriding the application with a mutable tag, clear the default digest as well:

```bash
helm upgrade my-typemill typemill/typemill \
  --set image.tag=v2.29.2 \
  --set image.digest=
```

## Uninstalling

```bash
helm uninstall my-typemill
```

> **Note:** With the default `persistence.retain=true`, chart-managed PersistentVolumeClaims
> remain after uninstall. To remove all data intentionally:
>
> ```bash
> kubectl delete pvc my-typemill
> ```

## License

This Helm chart is licensed under the MIT License. See [LICENSE](LICENSE) for details.

Typemill itself is licensed under the [MIT License](https://github.com/typemill/typemill/blob/master/LICENSE).
