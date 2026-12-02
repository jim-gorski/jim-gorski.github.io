#!/usr/bin/env bash
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
tmp_dir="$(mktemp -d)"
cleanup() {
  rm -rf "$tmp_dir"
}
trap cleanup EXIT

release_json="$tmp_dir/latest-release.json"
curl --fail --silent --show-error --location --output "$release_json" \
  https://api.github.com/repos/gohugoio/hugo/releases/latest

latest_version="$(sed -n 's/^[[:space:]]*"tag_name":[[:space:]]*"v\([^"]*\)".*/\1/p' "$release_json" | head -n 1)"
if [ -z "$latest_version" ]; then
  printf 'ERROR: Could not resolve the latest Hugo release.\n' >&2
  exit 1
fi

hugo_bin="$($repo_root/scripts/install-hugo.sh "$latest_version")"
"$hugo_bin" \
  --minify \
  --panicOnWarning \
  --logLevel info \
  --baseURL https://www.jimgorski.net/ \
  --destination "$tmp_dir/output"

"$repo_root/scripts/verify-generated-site.sh" "$tmp_dir/output"
printf 'Latest Hugo smoke test passed: %s\n' "$latest_version"
