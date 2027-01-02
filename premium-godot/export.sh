#!/usr/bin/env bash
# Run from the repository root on Linux.
set -euo pipefail
root="$PWD"
temp=$(mktemp -d)
trap 'rm -rf "$temp"' EXIT
cd "$temp"
url=https://github.com/godotengine/godot/releases/download/4.8-stable/Godot_v4.8-stable
curl -fsSL --retry 3 "${url}_linux.x86_64.zip" -o editor.zip
curl -fsSL --retry 3 "${url}_export_templates.tpz" -o templates.zip
sha256sum -c <<'HASH'
df6cc1aa1dab73ae61bfe9607a4cbcd8e9d8312f1c2792bc7234c2c3bb3b8893  editor.zip
b8469c093e25fab3b78c8e3e12474cd962550116ba363eac7bb83adc9c730c78  templates.zip
HASH
unzip -q editor.zip
editor="$temp/Godot_v4.8-stable_linux.x86_64"
export XDG_DATA_HOME="$temp/share"
unzip -q templates.zip 'templates/linux_release.x86_64' 'templates/windows_release_x86_64.exe' 'templates/web*release*.zip' 'templates/version.txt'
mkdir -p "$XDG_DATA_HOME/godot/export_templates"
mv templates "$XDG_DATA_HOME/godot/export_templates/4.8.stable"
mkdir -p "$root/dist/premium" "$root/dist/downloads" "$temp/win" "$temp/linux"
cd "$root/premium-godot"
for tile in 2073 2074; do
  curl -fsSL --max-time 40 --retry 2 "https://s3.amazonaws.com/elevation-tiles-prod/terrarium/12/$tile/1525.png" -o "$temp/$tile.png"
done
LG_TILES="$temp" "$editor" --headless -s res://elevation.gd
test -s data/terrain.json
"$editor" --headless --editor --import --quit
timeout 90 "$editor" --headless --script res://bake_sectors.gd | tee "$temp/bake"
grep -q LG404_BAKED "$temp/bake"
timeout 150 "$editor" --headless --fixed-fps 60 -- --self-test 2>&1 | tee "$temp/qa"
grep -q 'LG404_QA' "$temp/qa"
! grep -qE 'SCRIPT ERROR|ERROR:|FAIL:|ObjectDB instances were leaked' "$temp/qa" || exit 1
GODOT="$editor" bash ../qa/omega.sh
XDG_DATA_HOME="$temp/daily-profile" timeout 90 "$editor" --headless -s res://qa_daily.gd 2>&1 | tee "$temp/daily"
grep -q "LG404_DAILY true" "$temp/daily"
! grep -qE 'SCRIPT ERROR|ERROR:|FAIL:|ObjectDB instances were leaked' "$temp/daily" || exit 1
XDG_DATA_HOME="$temp/world-profile" timeout 90 "$editor" --headless -s res://qa_world.gd 2>&1 | tee "$temp/world"
grep -q "LG404_WORLD true" "$temp/world"
! grep -qE "SCRIPT ERROR|ERROR:|FAIL:|ObjectDB instances were leaked" "$temp/world" || exit 1
XDG_DATA_HOME="$temp/sector-profile" timeout 90 "$editor" --headless -s res://qa_sectors.gd 2>&1 | tee "$temp/sectors"
grep -q "LG404_SECTOR_QA true" "$temp/sectors"
! grep -qE 'SCRIPT ERROR|ERROR:|FAIL:|ObjectDB instances were leaked' "$temp/sectors" || exit 1
XDG_DATA_HOME="$temp/radio-profile" timeout 80 "$editor" --headless -s res://qa_radio.gd 2>&1 | tee "$temp/radio"
grep -q "LG404_RADIO_QA true" "$temp/radio"
! grep -qE 'SCRIPT ERROR|ERROR:|FAIL:|ObjectDB instances were leaked' "$temp/radio" || exit 1
XDG_DATA_HOME="$temp/radio-game-profile" timeout 120 "$editor" --headless -s res://qa_radio_game.gd 2>&1 | tee "$temp/radio-game"
grep -q "LG404_RADIO_GAME true" "$temp/radio-game"
! grep -qE 'SCRIPT ERROR|ERROR:|FAIL:|ObjectDB instances were leaked' "$temp/radio-game" || exit 1
XDG_DATA_HOME="$temp/terrain-sector-profile" timeout 90 "$editor" --headless -s res://qa_terrain_sectors.gd 2>&1 | tee "$temp/terrain-sector"
grep -q "LG404_TERRAIN_SECTORS true" "$temp/terrain-sector"
! grep -qE 'SCRIPT ERROR|ERROR:|FAIL:|ObjectDB instances were leaked' "$temp/terrain-sector" || exit 1
XDG_DATA_HOME="$temp/terrain-live-profile" timeout 120 "$editor" --headless -s res://qa_terrain_live.gd 2>&1 | tee "$temp/terrain-live"
grep -q "LG404_TERRAIN_LIVE true" "$temp/terrain-live"
! grep -qE 'SCRIPT ERROR|ERROR:|FAIL:|ObjectDB instances were leaked' "$temp/terrain-live" || exit 1
XDG_DATA_HOME="$temp/visual-material-profile" timeout 90 "$editor" --headless -s res://qa_visual_material.gd 2>&1 | tee "$temp/visual-material"
grep -q "LG404_VISUAL_MATERIAL true" "$temp/visual-material"
! grep -qE 'SCRIPT ERROR|SHADER ERROR|ERROR:|FAIL:|ObjectDB instances were leaked' "$temp/visual-material" || exit 1
XDG_DATA_HOME="$temp/drivetrain-profile" timeout 90 "$editor" --headless -s res://qa_drivetrain.gd 2>&1 | tee "$temp/drivetrain"
grep -q "LG404_DRIVETRAIN true" "$temp/drivetrain"
! grep -qE 'SCRIPT ERROR|SHADER ERROR|ERROR:|FAIL:|ObjectDB instances were leaked' "$temp/drivetrain" || exit 1
XDG_DATA_HOME="$temp/city-schedule-profile" timeout 90 "$editor" --headless -s res://qa_city_schedule.gd 2>&1 | tee "$temp/city-schedule"
grep -q "LG404_CITY_SCHEDULE true" "$temp/city-schedule"
! grep -qE 'SCRIPT ERROR|SHADER ERROR|ERROR:|FAIL:|ObjectDB instances were leaked' "$temp/city-schedule" || exit 1
XDG_DATA_HOME="$temp/economy-profile" timeout 90 "$editor" --headless -s res://qa_economy.gd 2>&1 | tee "$temp/economy"
grep -q "LG404_ECONOMY true" "$temp/economy"
! grep -qE 'SCRIPT ERROR|SHADER ERROR|ERROR:|FAIL:|ObjectDB instances were leaked' "$temp/economy" || exit 1
XDG_DATA_HOME="$temp/events-profile" timeout 90 "$editor" --headless -s res://qa_events.gd 2>&1 | tee "$temp/events"
grep -q "LG404_EVENTS true" "$temp/events"
! grep -qE 'SCRIPT ERROR|SHADER ERROR|ERROR:|FAIL:|ObjectDB instances were leaked' "$temp/events" || exit 1
XDG_DATA_HOME="$temp/mystery-archive-profile" timeout 90 "$editor" --headless -s res://qa_mystery_archive.gd 2>&1 | tee "$temp/mystery-archive"
grep -q "LG404_MYSTERY_ARCHIVE true" "$temp/mystery-archive"
! grep -qE 'SCRIPT ERROR|SHADER ERROR|ERROR:|FAIL:|ObjectDB instances were leaked' "$temp/mystery-archive" || exit 1
XDG_DATA_HOME="$temp/release-safety-profile" timeout 90 "$editor" --headless -s res://qa_release_safety.gd 2>&1 | tee "$temp/release-safety"
grep -q "LG404_RELEASE_SAFETY true" "$temp/release-safety"
! grep -qE 'SCRIPT ERROR|SHADER ERROR|ERROR:|FAIL:|ObjectDB instances were leaked' "$temp/release-safety" || exit 1
python3 "$root/qa/021/heritage_map.py"
XDG_DATA_HOME="$(mktemp -d)" timeout 90 "$editor" --headless -s res://qa_town.gd 2>&1 | tee "$temp/town"
grep -q "LG404_TOWN true" "$temp/town"
! grep -qE 'SCRIPT ERROR|ERROR:|FAIL:' "$temp/town" || exit 1
XDG_DATA_HOME="$(mktemp -d)" "$editor" --headless -s "$root/qa/021/stream.gd" | tee "$temp/stream-021"
grep -q "LG404_021 STREAM_AND_PROFILES OK" "$temp/stream-021"
grep -q "LG404_HERITAGE_4_OK" "$temp/stream-021"
grep -q "LG404_021_STATION_PARK_OK" "$temp/stream-021"
"$editor" --headless --export-release Web "$root/dist/premium/index.html"
python3 "$root/pwa/patch_export.py" "$root/dist/premium/index.html"
"$editor" --headless --export-release Windows "$temp/win/LaGarriga.exe"
"$editor" --headless --export-release Linux "$temp/linux/LaGarriga.x86_64"
test -s "$temp/win/LaGarriga.exe"
test -s "$temp/win/LaGarriga.pck"
test -s "$root/dist/premium/index.wasm"
chmod +x "$temp/linux/LaGarriga.x86_64"
timeout 150 "$temp/linux/LaGarriga.x86_64" --headless --fixed-fps 60 -- --self-test --lite 2>&1 | tee "$temp/linux-qa"
grep -q LG404_QA "$temp/linux-qa"
grep -q "cached=true" "$temp/linux-qa"
! grep -qE 'ERROR:|FAIL:|ObjectDB instances were leaked' "$temp/linux-qa" || exit 1
XDG_DATA_HOME="$temp/pilot-data" timeout 150 "$temp/linux/LaGarriga.x86_64" --headless --fixed-fps 60 -- --overdrive --pilot-test --touch 2>&1 | tee "$temp/pilot-qa"
grep -q '^LG404_PILOT ok=true laps=6 ' "$temp/pilot-qa"
! grep -qE 'ERROR:|FAIL:|ObjectDB instances were leaked' "$temp/pilot-qa" || exit 1
cp README.md ../ATTRIBUTION.md Instalar.cmd Medir-GPU.cmd PC-Ultra.cmd JUGAR.cmd JUGAR-ULTRA.cmd JUGAR-LIGERO.cmd "$temp/win/"
cp README.md ../ATTRIBUTION.md instalar.sh medir-gpu.sh pc-ultra.sh jugar-ligero.sh "$temp/linux/"
(cd "$temp/linux" && bash instalar.sh && cmp LaGarriga.pck "$XDG_DATA_HOME/LaGarrigaVice404/Alpha013/LaGarriga.pck")
(cd "$temp/win" && zip -q "$root/dist/downloads/Windows.zip" *)
(cd "$temp/linux" && zip -q "$root/dist/downloads/Linux.zip" *)
cp ../ATTRIBUTION.md "$root/dist/premium/"
bash "$root/packaging/desktop.sh" "$root/dist/downloads" "$temp" "$root/packaging"
export LG_CAPTURE="$root/dist/passeig.png"
LIBGL_ALWAYS_SOFTWARE=1 timeout 120 xvfb-run -a "$temp/linux/LaGarriga.x86_64" --rendering-method gl_compatibility --audio-driver Dummy -- --capture-qa
test -s "$LG_CAPTURE"
for room in 35 36 37 38; do test -s "$root/dist/room$room.png"; done
for heritage in 920965563 920965564 920965566 920965567 placa station congost silenci pont parking jardi; do
  test -s "$root/dist/heritage-$heritage.png"
done
LG_VISUAL_DIR="$root/dist" XDG_DATA_HOME="$temp/visual-render-profile" LIBGL_ALWAYS_SOFTWARE=1 timeout 150 xvfb-run -a "$editor" --rendering-method gl_compatibility --audio-driver Dummy -s res://qa_visual_render.gd 2>&1 | tee "$temp/visual-render"
grep -q "LG404_VISUAL_RENDER true" "$temp/visual-render"
! grep -qE 'SCRIPT ERROR|SHADER ERROR|ERROR:|FAIL:|ObjectDB instances were leaked' "$temp/visual-render" || exit 1
for image in day rain night heritage-920965566 heritage-920965567 passeig-day passeig-night station; do test -s "$root/dist/visual-$image.png"; done
if [[ "${GITHUB_EVENT_NAME:-}" == pull_request ]]; then
  for quality in deck lite; do
    LIBGL_ALWAYS_SOFTWARE=1 timeout 130 xvfb-run -a "$temp/linux/LaGarriga.x86_64" --rendering-method gl_compatibility --audio-driver Dummy -- --benchmark-short "--$quality" > "$temp/$quality.log" 2>&1 || { tail -40 "$temp/$quality.log"; exit 1; }
    echo "LG404_COMPARE $quality"
    grep LG404_BENCH "$temp/$quality.log"
    if [[ "$quality" == lite ]]; then
      cp "$(ls -t "$XDG_DATA_HOME"/LaGarrigaVice404-Premium/benchmark-404-*.json | head -1)" "$root/dist/benchmark-flat-candidate.json"
    fi
  done
  for variant in flat-control live-control live-candidate; do
    args=()
    [[ "$variant" == live-* ]] && args+=(--benchmark-live)
    [[ "$variant" == *-control ]] && args+=(--benchmark-unbatched)
    export LG_BENCH_CAPTURE="$root/dist/benchmark-$variant.png"
    XDG_DATA_HOME="$temp/bench-$variant" LIBGL_ALWAYS_SOFTWARE=1 timeout 130 xvfb-run -a "$temp/linux/LaGarriga.x86_64" --rendering-method gl_compatibility --audio-driver Dummy -- --benchmark-short --lite "${args[@]}" > "$temp/$variant.log" 2>&1 || { cat "$temp/$variant.log"; exit 1; }
    echo "LG404_COMPARE $variant"
    cat "$temp/$variant.log"
    cp "$temp/bench-$variant"/LaGarrigaVice404-Premium/benchmark-404-*.json "$root/dist/benchmark-$variant.json"
  done
  python3 "$root/qa/compare_091.py" "$root/dist"
fi
for shot in noon sunset rain night; do test -s "$root/dist/pilot-$shot.png"; done
mkdir -p "$root/dist/classic"
mv "$root/dist/index.html" "$root/dist/classic/index.html"
sed -i 's/RC4\.1/RC4.2/g' "$root/dist/classic/index.html"
cp ../ATTRIBUTION.md "$root/dist/classic/"
cp portal.html "$root/dist/index.html"
cp "$root/manifest.webmanifest" "$root/sw.js" "$root/dist/"
mkdir -p "$root/dist/pwa"
cp -R "$root/pwa/." "$root/dist/pwa/"
(cd "$root/dist/downloads" && sha256sum Windows.zip Linux.zip LaGarriga-Setup-x64.exe LaGarriga-x86_64.AppImage > SHA256.txt)
python3 "$root/packaging/stamp_pages.py" "$root/dist"
cp smoke.cjs "$root/DEVELOPMENT-STATE-404.json" "$temp/"
cd "$temp"
npm install --ignore-scripts --no-audit --no-fund playwright-core@1.51.1
python3 -m http.server 8774 --bind 127.0.0.1 --directory "$root/dist" >server.log 2>&1 &
server=$!
timeout 480 node smoke.cjs
cp menu.png play.png radio.png pwa-performance.json "$root/"
kill "$server"

if [[ "${GITHUB_HEAD_REF:-}" == feature/alpha-021-authenticity ]]; then
  LG_PLAYWRIGHT_MODULES="$temp/node_modules" bash "$root/qa/021/compare.sh" "$root" "$editor"
fi
