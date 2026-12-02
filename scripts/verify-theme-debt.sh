#!/usr/bin/env bash
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

forbidden_paths=(
  "themes/hugo-tranquilpeak-theme/Gruntfile.js"
  "themes/hugo-tranquilpeak-theme/package.json"
  "themes/hugo-tranquilpeak-theme/package-lock.json"
  "themes/hugo-tranquilpeak-theme/src"
  "themes/hugo-tranquilpeak-theme/tasks"
  "themes/hugo-tranquilpeak-theme/static/js/script-yqzy9wdlzix4lbbwdnzvwx3egsne77earqmn73v9uno8aupuph8wfguccut.min.js"
)

for path in "${forbidden_paths[@]}"; do
  if [ -e "$repo_root/$path" ]; then
    printf 'ERROR: Obsolete theme asset remains: %s\n' "$path" >&2
    exit 1
  fi
done

if grep -RniE --include='*.html' --include='*.js' --include='*.toml' \
  'jquery|fancybox|highlight\.js|prism\.js|algolia|moment\.js|MathJax' \
  "$repo_root/config.toml" \
  "$repo_root/themes/hugo-tranquilpeak-theme/layouts" \
  "$repo_root/themes/hugo-tranquilpeak-theme/static"; then
  printf 'ERROR: Obsolete client dependency remains.\n' >&2
  exit 1
fi

test -s "$repo_root/themes/hugo-tranquilpeak-theme/static/js/site.js"
printf 'Theme dependency verification passed.\n'
