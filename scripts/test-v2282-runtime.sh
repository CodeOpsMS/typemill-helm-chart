#!/usr/bin/env bash
set -Eeuo pipefail
exec bash "$(dirname "${BASH_SOURCE[0]}")/test-v228-auth-runtime.sh" 2.28.2 "$@"
