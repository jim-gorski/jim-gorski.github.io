#!/usr/bin/env bash
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
pinned_version="$(tr -d '[:space:]' < "$repo_root/.hugo-version")"
requested_version="${1:-$pinned_version}"
install_root="${HUGO_INSTALL_ROOT:-$repo_root/.tools/hugo}"

if [ -z "$requested_version" ]; then
  printf 'ERROR: Hugo version is empty.\n' >&2
  exit 1
fi

case "$(uname -s)" in
  Darwin)
    platform="darwin-universal"
    archive_type="pkg"
    ;;
  Linux)
    case "$(uname -m)" in
      x86_64|amd64) platform="linux-amd64" ;;
      arm64|aarch64) platform="linux-arm64" ;;
      *)
        printf 'ERROR: Unsupported Linux architecture: %s\n' "$(uname -m)" >&2
        exit 1
        ;;
    esac
    archive_type="tar.gz"
    ;;
  *)
    printf 'ERROR: Unsupported operating system: %s\n' "$(uname -s)" >&2
    exit 1
    ;;
esac

asset="hugo_${requested_version}_${platform}.${archive_type}"
install_dir="$install_root/$requested_version/$platform"
hugo_bin="$install_dir/hugo"

if [ -x "$hugo_bin" ]; then
  case "$($hugo_bin version)" in
    "hugo v${requested_version} "*|"hugo v${requested_version}+"*|"hugo v${requested_version}-"*)
      printf '%s\n' "$hugo_bin"
      exit 0
      ;;
  esac
fi

tmp_dir="$(mktemp -d)"
cleanup() {
  rm -rf "$tmp_dir"
}
trap cleanup EXIT

archive="$tmp_dir/$asset"
release_url="https://github.com/gohugoio/hugo/releases/download/v${requested_version}"
curl --fail --silent --show-error --location --output "$archive" "$release_url/$asset"

expected_checksum=""
if [ "$requested_version" = "$pinned_version" ]; then
  expected_checksum="$(awk -v asset="$asset" '$2 == asset { print $1 }' "$repo_root/.hugo-checksums")"
fi

if [ -z "$expected_checksum" ]; then
  checksums="$tmp_dir/checksums.txt"
  curl --fail --silent --show-error --location --output "$checksums" \
    "$release_url/hugo_${requested_version}_checksums.txt"
  expected_checksum="$(awk -v asset="$asset" '$2 == asset { print $1 }' "$checksums")"
fi

if [ -z "$expected_checksum" ]; then
  printf 'ERROR: No official checksum found for %s.\n' "$asset" >&2
  exit 1
fi

if command -v sha256sum >/dev/null 2>&1; then
  actual_checksum="$(sha256sum "$archive" | awk '{ print $1 }')"
else
  actual_checksum="$(shasum -a 256 "$archive" | awk '{ print $1 }')"
fi

if [ "$actual_checksum" != "$expected_checksum" ]; then
  printf 'ERROR: Checksum mismatch for %s.\n' "$asset" >&2
  exit 1
fi

case "$archive_type" in
  pkg)
    expanded="$tmp_dir/expanded"
    pkgutil --expand-full "$archive" "$expanded"
    extracted_hugo="$expanded/Payload/hugo"
    ;;
  tar.gz)
    extracted="$tmp_dir/extracted"
    mkdir -p "$extracted"
    tar -xzf "$archive" -C "$extracted"
    extracted_hugo="$extracted/hugo"
    ;;
esac

if [ ! -x "$extracted_hugo" ]; then
  printf 'ERROR: Hugo binary was not found in %s.\n' "$asset" >&2
  exit 1
fi

mkdir -p "$install_dir"
install -m 0755 "$extracted_hugo" "$hugo_bin.tmp"
mv "$hugo_bin.tmp" "$hugo_bin"

case "$($hugo_bin version)" in
  "hugo v${requested_version} "*|"hugo v${requested_version}+"*|"hugo v${requested_version}-"*) ;;
  *)
    printf 'ERROR: Installed Hugo binary has an unexpected version.\n' >&2
    exit 1
    ;;
esac

printf 'Installed checksum-verified Hugo %s for %s.\n' "$requested_version" "$platform" >&2
printf '%s\n' "$hugo_bin"
