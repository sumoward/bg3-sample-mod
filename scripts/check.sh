#!/usr/bin/env bash
set -euo pipefail

cd -- "$(dirname -- "$0")/.."

while IFS= read -r -d '' file; do
    luac5.4 -p "$file"
    printf 'Lua syntax: %s\n' "$file"
done < <(find Mods tests -type f -name '*.lua' -print0)

mod=Mods/BG3SampleMod
xmllint --noout "$mod/meta.lsx"
printf 'XML syntax: %s\n' "$mod/meta.lsx"
python3 -m json.tool "$mod/ScriptExtender/Config.json" >/dev/null
printf 'JSON syntax: %s\n' "$mod/ScriptExtender/Config.json"

lua5.4 tests/server.lua "$mod/ScriptExtender/Lua"
