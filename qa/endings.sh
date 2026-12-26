#!/usr/bin/env bash
# One empty profile per complete playthrough, choose through the actual menu.
set -euo pipefail
cd "$(dirname "$0")/../premium-godot"
if (( $# == 0 )); then set -- 0 1 2 4 5; fi
for count in "$@"; do
    case "$count" in 0|1|2|3|4|5) ;; *) exit 2 ;; esac
    out=$(mktemp -d)
    XDG_DATA_HOME="$out" "${GODOT:-godot}" --headless --fixed-fps 20 -s journey.gd -- --publish-count "$count" 2>&1 | tee "$out/run.log"
    awk -v votes="$count" '
        /^COMPLETE / { if ($2 != ++chapters) invalid=1 }
        /^CHOICE / { decisions++; if ($5=="true") yes++ }
        /^JOURNEY 45\/45 / { finish++ }
        /ERROR:|FAIL:|ObjectDB instances were leaked/ { invalid=1 }
        END { if (invalid || chapters!=45 || decisions!=5 || yes+0!=votes || finish!=1) exit 1 }
    ' "$out/run.log"
done
