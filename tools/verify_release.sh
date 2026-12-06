#!/usr/bin/env bash
set -euo pipefail

archive="${1:?usage: verify_release.sh ARCHIVE EXPECTED_VERSION}"
expected_version="${2:?usage: verify_release.sh ARCHIVE EXPECTED_VERSION}"
package_root="loyal-critters-${expected_version}"

test -f "$archive"

required_entries=(
  "$package_root/modinfo.lua"
  "$package_root/modmain.lua"
  "$package_root/modicon.tex"
  "$package_root/modicon.xml"
  "$package_root/LICENSE"
  "$package_root/THIRD_PARTY_NOTICES.md"
  "$package_root/scripts/loyalcritters/aggro.lua"
  "$package_root/scripts/loyalcritters/camera.lua"
  "$package_root/scripts/loyalcritters/extensions.lua"
  "$package_root/scripts/loyalcritters/lighting.lua"
  "$package_root/scripts/loyalcritters/nutrition.lua"
  "$package_root/scripts/loyalcritters/ownership.lua"
  "$package_root/scripts/loyalcritters/walter.lua"
)

entries="$(unzip -Z1 "$archive")"

for required_entry in "${required_entries[@]}"; do
  grep -Fqx "$required_entry" <<<"$entries" || {
    printf 'Missing release entry: %s\n' "$required_entry" >&2
    exit 1
  }
done

while IFS= read -r entry; do
  case "$entry" in
    "$package_root/"|\
    "$package_root/scripts/"|\
    "$package_root/scripts/loyalcritters/"|\
    "$package_root/modinfo.lua"|\
    "$package_root/modmain.lua"|\
    "$package_root/modicon.tex"|\
    "$package_root/modicon.xml"|\
    "$package_root/LICENSE"|\
    "$package_root/THIRD_PARTY_NOTICES.md"|\
    "$package_root/scripts/loyalcritters/"*.lua)
      ;;
    *)
      printf 'Unexpected release entry: %s\n' "$entry" >&2
      exit 1
      ;;
  esac
done <<<"$entries"

if grep -Eiq '(^|/)(mod\.manifest|[^/]*\.manifest)$' <<<"$entries"; then
  printf 'Generated manifest found in release archive\n' >&2
  exit 1
fi

archive_version="$(unzip -p "$archive" "$package_root/modinfo.lua" | sed -n \
  -e 's/^[[:space:]]*version[[:space:]]*=[[:space:]]*"\([^"]*\)".*/\1/p' \
  -e "s/^[[:space:]]*version[[:space:]]*=[[:space:]]*'\([^']*\)'.*/\1/p" \
  | head -n 1)"

test "$archive_version" = "$expected_version" || {
  printf 'Archive version %s does not match expected version %s\n' \
    "$archive_version" "$expected_version" >&2
  exit 1
}

unzip -tqq "$archive"
printf 'Verified %s (version %s, no generated manifests)\n' \
  "$archive" "$expected_version"
