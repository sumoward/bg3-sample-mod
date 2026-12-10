#!/usr/bin/env bash
set -euo pipefail

cd -- "$(dirname -- "$0")/.."

while IFS= read -r -d '' file; do
    luac5.4 -p "$file"
    printf 'Lua syntax: %s\n' "$file"
done < <(find Mods tests -type f -name '*.lua' -print0)

for file in Mods/*/meta.lsx Localization/*/*.xml; do
    xmllint --noout "$file"
    printf 'XML syntax: %s\n' "$file"
done
for file in Mods/*/ScriptExtender/Config.json; do
    python3 -m json.tool "$file" >/dev/null
    printf 'JSON syntax: %s\n' "$file"
done

lua5.4 tests/server.lua Mods/BG3SampleMod/ScriptExtender/Lua
lua5.4 tests/best-in-slot.lua Mods/BG3BestInSlot/ScriptExtender/Lua
