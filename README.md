# Typemill Helm Chart

[![Artifact Hub](https://img.shields.io/endpoint?url=https://artifacthub.io/badge/repository/typemill-helm-chart)](https://artifacthub.io/packages/helm/typemill-helm-chart/typemill)
[![Release](https://img.shields.io/github/v/release/CodeOpsMS/typemill-helm-chart?label=Chart%20Version)](https://github.com/CodeOpsMS/typemill-helm-chart/releases)
[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](charts/typemill/LICENSE)

> **This Helm chart is a custom helm chart packaged by Lämmerzahl GmbH.**
> There is no official support from Typemill itself.
> New Typemill images are detected automatically and proposed in a pull request.
> Publishing starts only after the reviewed pull request is merged.

## About Typemill

The open-source flat-file CMS to create websites and eBooks from Markdown.
Use it for handbooks, documentations, manuals, web-novels, traditional websites, and more.

- **Official Documentation:** https://typemill.net/getting-started
- **Typemill GitHub:** https://github.com/typemill/typemill
- **Docker Image:** https://hub.docker.com/r/kixote/typemill

## Chart Info

| | |
|---|---|
| **Kubernetes** | >= 1.19.0 |
| **Helm** | >= 3.8.0 |
| **License** | MIT |
| **Source** | [GitHub](https://github.com/CodeOpsMS/typemill-helm-chart) |
| **OCI Registry** | `ghcr.io/codeopsms/helm-charts/typemill` |

The upstream `kixote/typemill` image for Typemill v2.29.2 currently supports Linux/amd64.

## Prerequisites

- Kubernetes cluster (>= 1.19)
- Helm installed and configured — [See here](https://helm.sh/docs/intro/install/)
- A StorageClass for persistent storage (e.g. Longhorn, local-path)

## Install

### Via Helm Repository (GitHub Pages)

```bash
helm repo add typemill https://codeopsms.github.io/typemill-helm-chart/
helm repo update
helm install typemill typemill/typemill --namespace typemill --create-namespace
```

### Via OCI Registry (GHCR)

```bash
helm install typemill oci://ghcr.io/codeopsms/helm-charts/typemill \
  --namespace typemill --create-namespace
```

### Install with custom values

```bash
helm install typemill typemill/typemill -f my-values.yaml --namespace typemill --create-namespace
```

See [charts/typemill/README.md](charts/typemill/README.md) for the full parameter reference.

## Typemill v2.29.2 / Chart 2.5.2

The optional AI bootstrap now uses yq 4.55.1 pinned by its OCI index digest.
The Typemill image is unchanged. Check the
[upgrade notes](charts/typemill/README.md#typemill-v2292--chart-252)
if you override the yq image or reuse release values.

## Typemill v2.29.2 / Chart 2.5.1

This security update includes PHP 8.5.14 and fixes for administrator login,
password recovery and access to restricted pages. See the
[upgrade notes](charts/typemill/README.md#typemill-v2292--chart-251).

## Typemill v2.29.0 / Chart 2.5.0

With `hiderestrictedpageslive` enabled, child pages inherit their folder's access
restrictions. Sites using BetterSearch, AskTheDocs or MCP should update those
plugins alongside Typemill. Fresh installations get Cyanine 2.6.0. The chart
preserves edited content, media and themes across restarts and supports the first
administrator setup with AI enabled. [Upgrade notes](charts/typemill/README.md#typemill-v2290--chart-250)
and [upstream announcement](https://typemill.net/news/typemill-2-29-0-second-brain-with-claude-and-typemill).

## Typemill v2.28.3 / Chart 2.4.3

Security update with PHP 8.5.13 and refreshed upstream libraries. The verified
image remains pinned by digest even though the upstream Dockerfile now uses the
floating PHP 8.5 base tag. Existing values, Cyanine themes and persistent data
remain compatible.

See the [upgrade notes](charts/typemill/README.md#typemill-v2283--chart-243) and
[validation report](docs/operations/typemill-v2283-validation-2026-11-29.md).

## Typemill v2.28.2 / Chart 2.4.2

Fixes loss of the initial administrator password during setup and preserves stored
passwords when user updates omit the password field. The image is pinned by digest;
existing Helm values, Cyanine themes and persistent data remain compatible.

An upgrade prevents further loss but cannot reconstruct an already missing password
hash. See the [upgrade notes](charts/typemill/README.md#typemill-v2282--chart-242) and
[validation report](docs/operations/typemill-v2282-validation-2026-11-17.md).

## Typemill v2.28.1 / Chart 2.4.1

Security and stability update with verified image pinning, native fixes for fresh
Cyanine installations, and the prepared AI-bootstrap/tooling dependency refresh.
The v2.28.1 application starts without the historical theme-patching wrapper.

**Sites with password recovery enabled must configure their canonical FQDN,
including the URL scheme, before saving other settings.** Without it, recovery
emails are suppressed. Existing themes and settings are preserved; fresh sites
receive Cyanine 2.5.1 with a verified strict-mode restart path.

See the [upgrade notes](charts/typemill/README.md#typemill-v2281--chart-241) and
[validation report](docs/operations/typemill-v2281-validation-2026-11-05.md).

## Typemill v2.28.0 / Chart 2.4.0

Updates to stable Typemill v2.28.0 with multilingual folder-access security fixes,
a verified image digest and PHP 8.5.12. The hash-guarded theme-settings correction
remains necessary because the upstream fresh-site bug is still present in v2.28.0.
The existing compatibility option also covers this version; saved settings, themes,
plugins and all seven persistent paths are preserved.

Back up persistent data and review the
[upgrade notes](charts/typemill/README.md#typemill-v2280--chart-240) and
[validation report](docs/operations/typemill-v228-validation-2026-10-29.md).

## Typemill v2.27.1 / Chart 2.3.1

PHP security issue fixed: the default Docker image now includes patched **PHP 8.5.12**.
The image is pinned by digest, and the chart recognizes the reviewed new Cyanine
stock files so strict-mode restarts remain possible without overwriting custom themes.
An additional hash-guarded startup workaround corrects the upstream missing-theme-settings
fallback, preventing fresh-site HTTP 500 without writing persisted settings or themes.
See the [validation report](docs/operations/typemill-v2271-validation-2026-10-23.md).

Upstream describes this as an early, unfinished v2.28 snapshot for Docker users.
Back up persistent data and review the
[upgrade notes](charts/typemill/README.md#typemill-v2271--chart-231) before rollout.

## Upgrade notice for Typemill v2.26.x

Chart 2.2.0 is not a blanket Helm values/API breaking release, but upgrades from v2.25
require review of persisted security and proxy state:

- **XSS:** The new image contains the upstream fixes, but customized persisted Cyanine
  templates are never overwritten. Review preserved files against the upstream patch;
  otherwise the pod can start while the vulnerability remains.
- **Cyanine:** Verified old stock files are migrated automatically. Custom or missing files
  are preserved with warnings. Keep `securityMigrations.cyanineV226.failOnModified=false`
  until all custom files are reviewed; `true` intentionally blocks startup and leaves a
  `Recreate` deployment offline when any affected file has an unknown hash.
- **Proxy:** The chart neutralizes the new image-level proxy-detection default, but a
  persisted `proxy: true` remains active. Configure the exact immediate proxy IPs in
  `trustedproxies` and verify a `__Secure-typemill-session; Secure` login cookie before
  production rollout.
- **PHP compatibility:** The actual runtime compatibility break is the move to PHP 8.5
  and removal of PHP 8.1 support. Validate every persisted third-party plugin under PHP
  8.5 before rollout.
- **Helm command:** Do not use plain `--reuse-values`; it can retain the v2.25 image
  digest. Use `--reset-then-reuse-values` where supported and verify the rendered image.

See the [v2.26.x upgrade classification](charts/typemill/README.md#typemill-v226x-upgrade-classification)
for failure modes and the complete upgrade procedure.

## Quick Start Values

```yaml
persistence:
  enabled: true
  storageClass: "longhorn"
  size: 5Gi
  retain: true

typemill:
  timezone: "Europe/Berlin"

ingress:
  enabled: true
  className: "nginx"
  hosts:
    - host: typemill.example.com
      paths:
        - path: /
          pathType: Prefix
```

## First-Time Setup

1. Keep the Ingress disabled and reach the setup wizard through an authenticated
   administration path such as `kubectl port-forward`, or configure HTTPS, proxy
   detection, and the exact trusted proxy source IPs before exposing the site.
2. Access `/tm/setup` and create the admin user. Do not submit setup credentials over
   an unencrypted public HTTP endpoint.
3. When using a reverse proxy, set `typemill.proxyDetection=true`, configure its exact
   source IPs under **Settings → System → Trusted IPs for proxies**, and verify HTTPS
   links and redirects before opening the site to users. The login response should set a
   `__Secure-typemill-session` cookie with the `Secure` attribute; a plain
   `typemill-session` cookie means HTTPS proxy detection is not effective.

## Migrating from an Existing Installation

Create a backup of your existing **settings**, **content**, **media**, **plugins**, **themes**, and **data** directories.
Copy them into the PVC of the new Typemill deployment.
If deploying behind a proxy with TLS, configure `trustedproxies` in
`settings/settings.yaml` or through the admin UI. For a subpath deployment the proxy
must also send `X-Forwarded-Prefix`. The chart defaults `typemill.proxyDetection=false`
to neutralize the image's trust-all default; a persisted `proxy: true` remains active.

## Automation

This repository automates discovery, validation, and publishing while retaining a review gate:

| What | How | Interval |
|------|-----|----------|
| New Typemill Docker image | Auto-update workflow opens a version-and-digest PR | Every 6 hours |
| GitHub Actions updates | Dependabot PRs; allowlisted minor/patch updates auto-merge after required checks | Weekly |
| Docker dependency updates | Dependabot PRs with manual digest and chart-version review | Daily |
| GitHub Pages Helm repository | Healthcheck verifies `gh-pages` and `index.yaml` | Daily |

Chart releases are published from `main` after the update PR has passed the required Helm 3 and Helm 4 checks and has been merged.
The repository setting that allows GitHub Actions to create pull requests must remain enabled.

### GitHub Pages Helm Repository

The classic Helm repository is published from the `gh-pages` branch. Do not delete this branch: Artifact Hub indexes `https://codeopsms.github.io/typemill-helm-chart/index.yaml` from there.

If the branch or the published index is missing, restore `gh-pages` from the last known good commit and run the `Release Helm Charts` workflow manually. Repository admins may also need to re-enable GitHub Pages with source `Deploy from a branch`, branch `gh-pages`, folder `/`.

## Development

### Updating yq or BusyBox

Start from the current release or a tag-only Dependabot branch. Run one update
per patch release. The helper uses Python 3, curl and Mike Farah's yq v4.
Choose the reviewed release tag, then check the diff and run the tests.

```bash
scripts/update-tool-image.py yq 4.55.1
# For the connectivity test use scripts/update-tool-image.py busybox 1.38.0
git diff --check
scripts/verify-image-digests.sh
helm unittest charts/typemill
```

The helper updates the tag, index digest, Artifact Hub annotations, tests,
chart version and current reference documentation. Review the release notes
and security classification before merging. The Typemill application and the
historical migration image are outside this helper's scope.

CI compares rendered tags with the named Artifact Hub entries and checks
pins against Docker Hub even if the chart version check fails. The verifier
uses Helm, curl, jq and Mike Farah's yq v4.

### Linting

```bash
helm lint charts/typemill --strict
```

### Unit Tests

```bash
helm plugin install https://github.com/helm-unittest/helm-unittest
helm unittest charts/typemill
```

CI validates the chart with helm-unittest 1.2.1 and pinned Helm 3/4 versions.
The required Helm 3.21.3 / 4.2.3 checks remain in place alongside current stable
Helm 3.22.1 / 4.3.1 compatibility checks.

### Template Rendering

```bash
helm template test-release charts/typemill
```

## Feature Request or Bug Found?

Please open a GitHub issue: [typemill-helm-chart](https://github.com/CodeOpsMS/typemill-helm-chart/issues)

## Maintainer

**Manfred Lämmerzahl** — [Lämmerzahl GmbH](https://www.laemmerzahl.de)

## License

MIT — see [charts/typemill/LICENSE](charts/typemill/LICENSE)
