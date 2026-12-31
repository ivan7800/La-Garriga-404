#!/usr/bin/env bash
set -euo pipefail
root=$1
editor=$2
workspace=$(mktemp -d)
trap 'rm -rf "$workspace"' EXIT
output="$root/qa/021/browser-evidence"
mkdir -p "$output" "$workspace/site"/{014,020,021}
for item in 014:8e7d1d4f83d62775d393cb1321349ea93a4cb697 020:1bfa70821e869bad06720fe27ff579312b9f5280; do
  version=${item%%:*}; sha=${item#*:}
  git -C "$root" fetch --no-tags --depth=1 origin "$sha"
  mkdir -p "$workspace/$version"
  git -C "$root" archive "$sha" premium-godot | tar -x -C "$workspace/$version"
  cd "$workspace/$version/premium-godot"
  "$editor" --headless --editor --import --quit
  "$editor" --headless --script res://bake_sectors.gd
  "$editor" --headless --export-release Web "$workspace/site/$version/index.html"
done
cp "$root/dist/premium"/index.* "$workspace/site/021/"
sed -i '\|script defer src="../pwa/install.js"|d' "$workspace/site/021/index.html"
# Use unchanged engine export for candidate; PWA script is tested separately by smoke.
for version in 014 020 021; do
  wc -c "$workspace/site/$version"/index.* > "$output/$version-sizes.txt"
done
python3 -m http.server 8775 --bind 127.0.0.1 --directory "$workspace/site" >"$workspace/server.log" 2>&1 &
server=$!
trap 'kill "$server" 2>/dev/null || true; rm -rf "$workspace"' EXIT
# Node module resolution uses the temp directory where export.sh installed Playwright.
cp "$root/qa/021/browser.cjs" "$workspace/compare-browser.cjs"
# compare.sh is invoked from npm directory; use its module path via NODE_PATH from caller.
for attempt in {1..30}; do
  if curl --fail --silent --output /dev/null http://127.0.0.1:8775/021/index.html; then break; fi
  sleep 1
done
curl --fail --silent --output /dev/null http://127.0.0.1:8775/021/index.html
NODE_PATH="$LG_PLAYWRIGHT_MODULES" timeout 900 node "$workspace/compare-browser.cjs" "$output"
