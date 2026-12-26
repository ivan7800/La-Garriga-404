#!/usr/bin/env bash
# Run after Godot import and sector bake. Never read or write player data.
set -euo pipefail
cd "$(dirname "$0")/../premium-godot"
check() {
    local mark=$1
    shift
    local out
    out=$(mktemp -d)
    XDG_DATA_HOME="$out" timeout 150 "${GODOT:-godot}" --headless --fixed-fps 60 "$@" 2>&1 | tee "$out/run.log"
    grep -Eq "^$mark" "$out/run.log"
    if grep -Eq 'ERROR:|FAIL:|ObjectDB instances were leaked' "$out/run.log"; then exit 1; fi
}
check 'LG404_SAVE_QA ([1-9][0-9]*)/\1$' -s res://qa_saves.gd
check 'LG404_DRIVE ([1-9][0-9]*)/\1 passed$' -s res://overdrive/drive_test.gd
check 'LG404_MODES true$' -s res://qa_modes.gd
check 'LG404_FEEDBACK true$' -s "$PWD/../qa/014/feedback.gd"
check 'FOLLOWING 10/10$' -s "$PWD/../qa/014/traffic.gd"
check 'LG404_CONTACTS true$' -s "$PWD/../qa/omega/collisions.gd"
check 'LG404_MOBILE true$' -s "$PWD/../qa/014/mobile_controls.gd"
check 'LG404_PILOT ok=true laps=6 ' res://overdrive/pilot.tscn -- --pilot-test --touch
