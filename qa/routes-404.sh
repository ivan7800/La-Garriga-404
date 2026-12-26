#!/usr/bin/env bash
# Real route inputs at 20 physics ticks/s. No range = clean-profile acceptance run.
set -euo pipefail
cd "$(dirname "$0")/../premium-godot"
start=1
end=80
if (( $# != 0 )); then
    if (( $# != 2 )) || [[ ! $1 =~ ^([1-9]|[1-7][0-9]|80)$ || ! $2 =~ ^([1-9]|[1-7][0-9]|80)$ ]] || (( $1 > $2 )); then
        echo "Uso: $0 [primero último] (1–80)" >&2
        exit 2
    fi
    start=$1
    end=$2
fi
out=$(mktemp -d)
echo "Registro y perfil temporal en $out"
export XDG_DATA_HOME="$out"
"${GODOT:-godot}" --headless --fixed-fps 20 --script res://journey.gd -- --contracts "$@" 2>&1 | tee "$out/run.log"
awk -v first="$start" -v last="$end" '
BEGIN { expected = first }
/ERROR:|FAIL:|ObjectDB instances were leaked/ { invalid = 1 }
/^FIXTURE / { if (first == 1 || $4 != first-1) invalid = 1; fixture++ }
/^START / { if ($2 != first || $4 != last) invalid = 1; starts++ }
/^COMPLETE / { if ($2 != expected) invalid = 1; expected++ }
/^CONTRACTS / { if ($2 != last "/" last) invalid = 1; results++ }
/^Contact / { recoveries++ }
END {
    if (invalid || starts!=1 || results!=1 || fixture!=(first>1) || expected!=last+1) exit 1
    print (first>1 ? "FIXTURE" : "CLEAN"), first, last, "recoveries", recoveries+0
}' "$out/run.log"
