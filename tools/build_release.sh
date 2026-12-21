#!/usr/bin/env bash
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
release_ref="${1:-}"
output_dir="${2:-$repo_root/dist}"

mkdir -p "$output_dir"
output_dir="$(cd "$output_dir" && pwd)"

version="$(sed -n \
  -e 's/^[[:space:]]*version[[:space:]]*=[[:space:]]*"\([^"]*\)".*/\1/p' \
  -e "s/^[[:space:]]*version[[:space:]]*=[[:space:]]*'\([^']*\)'.*/\1/p" \
  "$repo_root/modinfo.lua" | head -n 1)"

test -n "$version"

if [[ -n "$release_ref" && "${release_ref#v}" != "$version" ]]; then
  printf 'Release ref %s does not match modinfo.lua version %s\n' \
    "$release_ref" "$version" >&2
  exit 1
fi

package_name="loyal-critters-${version}"
stage_dir="$output_dir/$package_name"
archive="$output_dir/$package_name.zip"

case "$stage_dir" in
  "$output_dir"/loyal-critters-*) ;;
  *) printf 'Unsafe staging path: %s\n' "$stage_dir" >&2; exit 1 ;;
esac
rm -rf "$stage_dir"
rm -f "$archive" "$archive.sha256"
mkdir -p "$stage_dir/scripts/loyalcritters"

install -m 0644 \
  "$repo_root/modinfo.lua" \
  "$repo_root/modmain.lua" \
  "$repo_root/modicon.tex" \
  "$repo_root/modicon.xml" \
  "$repo_root/LICENSE" \
  "$repo_root/THIRD_PARTY_NOTICES.md" \
  "$stage_dir/"
install -m 0644 "$repo_root"/scripts/loyalcritters/*.lua \
  "$stage_dir/scripts/loyalcritters/"

if find "$stage_dir" -type f \( -iname 'mod.manifest' -o -iname '*.manifest' \) \
  | grep -q .; then
  printf 'Generated manifest found in staging directory\n' >&2
  exit 1
fi

(
  cd "$output_dir"
  zip -X -q -r "$archive" "$package_name"
)

(
  cd "$output_dir"
  if command -v sha256sum >/dev/null; then
    checksum=(sha256sum)
  else
    checksum=(shasum -a 256)
  fi
  "${checksum[@]}" "$package_name.zip" > "$package_name.zip.sha256"
  "${checksum[@]}" -c "$package_name.zip.sha256"
)

"$repo_root/tools/verify_release.sh" "$archive" "$version"
printf 'Built %s\n' "$archive"
