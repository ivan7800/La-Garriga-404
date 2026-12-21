#!/bin/sh
set -eu
cd "$(dirname "$0")"
./LaGarriga.x86_64 -- --benchmark
printf 'Informes en %s/LaGarrigaVice404-Premium/\n' "${XDG_DATA_HOME:-$HOME/.local/share}"
