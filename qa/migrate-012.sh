#!/bin/bash
set -euo pipefail
old=$(realpath "$1")
root=$(cd "$(dirname "$0")/.." && pwd)
export XDG_DATA_HOME="$(mktemp -d)"
export LG404_ISOLATED=1
godot --path "$old/premium-godot" --headless --fixed-fps 60 --script "$old/qa/reload-011.gd" | grep -E '^(PRE |POST )'
for stage in upgrade reload; do
  godot --path "$root/premium-godot" --headless --fixed-fps 60 --script "$root/qa/migrate-012.gd" -- "$stage"
done
