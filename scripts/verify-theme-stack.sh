#!/usr/bin/env bash
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
theme_dir="$repo_root/themes/hugo-theme-stack"
swup_file="$repo_root/static/vendor/swup-4.10.0.min.js"
compiled_css="$repo_root/assets/css/stack-v4.0.3.min.css"

if [ -e "$repo_root/themes/hugo-tranquilpeak-theme" ]; then
  printf 'ERROR: Retired Tranquilpeak theme is still present.\n' >&2
  exit 1
fi

required_paths=(
  "$theme_dir/LICENSE"
  "$theme_dir/README.md"
  "$theme_dir/UPSTREAM_VERSION"
  "$theme_dir/assets/scss/style.scss"
  "$theme_dir/layouts/baseof.html"
  "$repo_root/layouts/baseof.html"
  "$repo_root/layouts/_partials/head/custom.html"
  "$repo_root/layouts/_partials/footer/custom.html"
  "$repo_root/assets/scss/custom.scss"
  "$compiled_css"
  "$repo_root/content/page/about/index.md"
  "$repo_root/content/page/archives/index.md"
  "$repo_root/static/css/site-overrides.css"
  "$repo_root/static/images/cover.jpg"
  "$swup_file"
)

for path in "${required_paths[@]}"; do
  if [ ! -s "$path" ]; then
    printf 'ERROR: Required Stack site file is missing: %s\n' "$path" >&2
    exit 1
  fi
done

if [ "$(tr -d '[:space:]' < "$theme_dir/UPSTREAM_VERSION")" != "v4.0.3" ]; then
  printf 'ERROR: Stack theme is not pinned to v4.0.3.\n' >&2
  exit 1
fi

expected_css_sha="fb0af92d85b226e82785537951364a80a790c7632f4fe197be152ded52ad7f2f"
if command -v sha256sum >/dev/null 2>&1; then
  actual_css_sha="$(sha256sum "$compiled_css" | awk '{ print $1 }')"
else
  actual_css_sha="$(shasum -a 256 "$compiled_css" | awk '{ print $1 }')"
fi

if [ "$actual_css_sha" != "$expected_css_sha" ]; then
  printf 'ERROR: Precompiled Stack stylesheet checksum mismatch.\n' >&2
  exit 1
fi

if ! grep -Fq 'theme = "hugo-theme-stack"' "$repo_root/config.toml"; then
  printf 'ERROR: Site configuration does not select Stack.\n' >&2
  exit 1
fi

if ! grep -Fq 'id="swup"' "$repo_root/layouts/baseof.html"; then
  printf 'ERROR: Swup content container is missing.\n' >&2
  exit 1
fi

expected_swup_sha="fc010a639ff3fb48796fddccf52b9aafbb9cab188a5c5dc4ed9dd9579195aad8"
if command -v sha256sum >/dev/null 2>&1; then
  actual_swup_sha="$(sha256sum "$swup_file" | awk '{ print $1 }')"
else
  actual_swup_sha="$(shasum -a 256 "$swup_file" | awk '{ print $1 }')"
fi

if [ "$actual_swup_sha" != "$expected_swup_sha" ]; then
  printf 'ERROR: Vendored Swup checksum mismatch.\n' >&2
  exit 1
fi

printf 'Stack v4.0.3 and Swup 4.10.0 verification passed.\n'
