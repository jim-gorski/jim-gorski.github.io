#!/usr/bin/env bash
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
required_version="$(tr -d '[:space:]' < "$repo_root/.hugo-version")"
hugo_bin="${1:-hugo}"

if [ -z "$required_version" ]; then
  printf 'ERROR: %s is empty.\n' "$repo_root/.hugo-version" >&2
  exit 1
fi

version_output="$($hugo_bin version)"

case "$version_output" in
  "hugo v${required_version} "*|"hugo v${required_version}+"*|"hugo v${required_version}-"*)
    printf 'Pinned Hugo version verified: %s\n' "$required_version"
    ;;
  *)
    printf 'ERROR: This site requires Hugo %s.\n' "$required_version" >&2
    printf 'Found: %s\n' "$version_output" >&2
    exit 1
    ;;
esac
