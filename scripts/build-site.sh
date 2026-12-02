#!/usr/bin/env bash
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
"$repo_root/scripts/verify-theme-stack.sh"
hugo_bin="$($repo_root/scripts/install-hugo.sh)"

"$repo_root/scripts/verify-hugo-version.sh" "$hugo_bin"
exec "$hugo_bin" \
  --minify \
  --panicOnWarning \
  --logLevel info \
  "$@"
