#!/usr/bin/env bash
set -Eeuo pipefail
exec bash "$(dirname "${BASH_SOURCE[0]}")/test-auth-runtime.sh" 2.28.2 "$@"
