#!/bin/bash
# Godot 4.8, Linux. Run after importing premium-godot.
set -euo pipefail
out=$(mktemp -d)
echo "Registros en $out"
cd "$(dirname "$0")/../premium-godot"
for n in {1..80}; do
  case $n in
    1|5|33|37|41|45|73|77) end=$((n+3)) ;;
    9|1[0-9]|2[0-9]|3[0-2]|49|5[0-9]|6[0-9]|7[0-2]) end=$n ;;
    *) continue ;;
  esac
  XDG_DATA_HOME="$(mktemp -d)" godot --headless --fixed-fps 20 --script res://journey.gd -- --contracts "$n" "$end" >"$out/$n.txt" 2>&1
  grep -q "^CONTRACTS $end/$end " "$out/$n.txt"
  if grep -Eq 'ERROR:|FAIL:|SCRIPT ERROR' "$out/$n.txt"; then exit 1; fi
  grep '^COMPLETE ' "$out/$n.txt"
done
