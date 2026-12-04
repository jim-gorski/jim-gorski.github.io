#!/usr/bin/env bash
set -euo pipefail

output_dir="${1:-output}"

required_files=(
  "404.html"
  "CNAME"
  "index.html"
  "index.xml"
  "sitemap.xml"
  "about/index.html"
  "archives/index.html"
  "categories/index.html"
  "css/site-overrides.css"
  "images/cover.jpg"
  "post/index.html"
  "post/the-person-who-solves-encrypted-email/index.html"
  "tags/index.html"
)

for relative_path in "${required_files[@]}"; do
  if [ ! -s "$output_dir/$relative_path" ]; then
    printf 'ERROR: Required generated file is missing: %s/%s\n' "$output_dir" "$relative_path" >&2
    exit 1
  fi
done

if [ "$(tr -d '\r\n' < "$output_dir/CNAME")" != "jimgorski.com" ]; then
  printf 'ERROR: Generated CNAME is not jimgorski.com.\n' >&2
  exit 1
fi

if ! grep -Eq '<h2 class=("site-description"|site-description)>[[:space:]]*[^<[:space:]]' "$output_dir/index.html"; then
  printf 'ERROR: Generated homepage is missing a sidebar subtitle.\n' >&2
  exit 1
fi
grep -Fq 'The Person Who Solves Encrypted Email' "$output_dir/index.html"
grep -Fq 'id=swup' "$output_dir/index.html"
grep -Fq 'swup-4.10.0.min.js' "$output_dir/index.html"
grep -Fq 'css/site-overrides.css' "$output_dir/index.html"
grep -Fq 'images/cover.jpg' "$output_dir/css/site-overrides.css"
grep -Fq 'I’m Jim Gorski' "$output_dir/about/index.html"

test -s "$output_dir/vendor/swup-4.10.0.min.js"

if grep -RniE --include='*.html' \
  'tranquilpeak|script-yqzy9wd' \
  "$output_dir"; then
  printf 'ERROR: Generated site references the retired theme.\n' >&2
  exit 1
fi

draft_paths=(
  "post/post-2026-07-04-latest.3/index.html"
  "post/post-2026-07-04-latest.2/index.html"
  "post/so-this-post-was-dumped-up-on-dropbox/index.html"
  "post/testing-my-janky-web-workflow-for-mobile/index.html"
  "post/trying-workflows-again/index.html"
  "post/still-hate-workflows/index.html"
  "post/making-progress/index.html"
  "post/get-my-alias-on/index.html"
  "post/learning-hugo/index.html"
  "post/workflows-are-still-trash/index.html"
  "post/workflows-are-hot-trash/index.html"
  "post/hugo-may-not-be-boss/index.html"
  "post/boycat-pic-is-back/index.html"
  "post/firstpost/index.html"
)

for relative_path in "${draft_paths[@]}"; do
  if [ -e "$output_dir/$relative_path" ]; then
    printf 'ERROR: Draft content was generated: %s/%s\n' "$output_dir" "$relative_path" >&2
    exit 1
  fi
done

printf 'Generated site verification passed: %s\n' "$output_dir"
