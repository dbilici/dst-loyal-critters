#!/usr/bin/env bash
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
lua_bin="${LUA_BIN:-lua5.1}"
luac_bin="${LUAC_BIN:-luac5.1}"

command -v "$lua_bin" >/dev/null
command -v "$luac_bin" >/dev/null

find "$repo_root" -name '*.lua' \
  -not -path "$repo_root/.git/*" \
  -not -path "$repo_root/dist/*" \
  -print0 | xargs -0 -n1 "$luac_bin" -p

for test_file in "$repo_root"/tests/*_spec.lua; do
  "$lua_bin" "$test_file"
done
