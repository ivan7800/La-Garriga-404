#!/usr/bin/env bash
# Fresh profile every time. The opening route covers the first getaway.
set -euo pipefail
cd "$(dirname "$0")/../premium-godot"
for run in 1 2 3; do
    out=$(mktemp -d)
    echo "Vuelta $run en $out"
    XDG_DATA_HOME="$out" "${GODOT:-godot}" --headless --fixed-fps 20 --script "$PWD/../qa/omega/slice.gd" 2>&1 | tee "$out/run.log"
    grep -qx 'LG404_SLICE true' "$out/run.log"
    if grep -Eq 'ERROR:|FAIL:|ObjectDB instances were leaked' "$out/run.log"; then exit 1; fi
done
