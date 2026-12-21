#!/usr/bin/env bash
set -eu
cd "$(dirname "$0")"
dir="${XDG_DATA_HOME:-$HOME/.local/share}/LaGarrigaVice404/Alpha013"
test -s LaGarriga.pck && test -s LaGarriga.x86_64 || { echo "Extrae el ZIP completo"; exit 1; }
mkdir -p "$(dirname "$dir")"
mkdir "$dir" || { echo "Elige la instalación existente o mueve la carpeta antes de reinstalar"; exit 1; }
install -m 755 LaGarriga.x86_64 pc-ultra.sh jugar-ligero.sh medir-gpu.sh "$dir/"
install -m 644 LaGarriga.pck README.md ATTRIBUTION.md "$dir/"
printf 'Instalado en %s\n' "$dir"
