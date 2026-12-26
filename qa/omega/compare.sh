#!/usr/bin/env bash
# ImageMagick compare returns 1 for a difference and 2 for an invalid input.
set -euo pipefail
cd "$(dirname "$0")/images"
compare_pair() {
    local rc=0 diff score
    test "$(identify -format '%wx%h' "$1")" = 1180x663
    test "$(identify -format '%wx%h' "$2")" = 1180x663
    diff=$(LC_ALL=C compare -metric MAE "$1" "$2" null: 2>&1) || rc=$?
    (( rc <= 1 )) || { echo "$diff" >&2; exit "$rc"; }
    score=$(sed -nE 's/.*\(([0-9.e+-]+)\).*/\1/p' <<<"$diff")
    printf '%s %s\n' "$2" "$score"
    LC_ALL=C awk -v n="$score" 'BEGIN {exit !(n!="" && n+0>=0 && n+0<=0.02)}'
}
compare_pair before.png after.png
for setting in night rain sunset; do
    compare_pair "before-$setting.png" "pilot-$setting.png"
done
