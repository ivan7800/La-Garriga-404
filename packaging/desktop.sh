#!/usr/bin/env bash
# Package the same PCKs that passed the binary checks.
set -euo pipefail
out="$1"
work="$2"
src="$3"
mkdir -p "$work/AppDir"
cp "$src/windows.nsi" "$work/win/"
(cd "$work/win" && makensis -INPUTCHARSET UTF8 windows.nsi)
cp "$work/win/LaGarriga-Setup-x64.exe" "$out/"
cp "$work/linux/"{LaGarriga.x86_64,LaGarriga.pck,ATTRIBUTION.md,README.md} "$work/AppDir/"
rsvg-convert -w 256 -h 256 "$src/linux.svg" -o "$work/AppDir/lagarriga.png"
cd "$work"
cat >AppDir/lagarriga.desktop <<'DESKTOP'
[Desktop Entry]
Type=Application
Name=La Garriga Vice 404
Exec=LaGarriga.x86_64
Icon=lagarriga
Categories=Game;
Terminal=false
DESKTOP
cat >AppDir/AppRun <<'APP'
#!/bin/sh
cd "$(dirname "$0")" || exit 1
exec ./LaGarriga.x86_64 "$@"
APP
chmod 755 AppDir/AppRun AppDir/LaGarriga.x86_64
download_component() {
  local project="$1" file="$2" id="$3" dest="$4"
  curl -fsSL --retry 2 "https://github.com/AppImage/$project/releases/download/continuous/$file" -o "$dest" ||
    curl -fsSL --retry 2 -H 'Accept: application/octet-stream' "https://api.github.com/repos/AppImage/$project/releases/assets/$id" -o "$dest"
}
download_component appimagetool appimagetool-x86_64.AppImage 715388534 appimagetool
echo 'e8c1169c4af66c3184d7ee110713d4be04befe671fa358e2c1591ee840553b03  appimagetool' | sha256sum -c -
chmod 755 appimagetool
download_component type2-runtime runtime-x86_64 657374641 runtime
echo '617aa77314d57c8b8e4fae9c3f0b35af7b30d5529cb69e98f64f92510ed98a46  runtime' | sha256sum -c -
ARCH=x86_64 ./appimagetool --appimage-extract-and-run --runtime-file "$work/runtime" AppDir "$out/LaGarriga-x86_64.AppImage"
timeout 180 "$out/LaGarriga-x86_64.AppImage" --appimage-extract-and-run --headless --fixed-fps 60 -- --self-test 2>&1 | tee appimage.log
grep -Eq 'LG404_QA ([0-9]+)/\1 passed' appimage.log
if grep -E 'ERROR:|FAIL:' appimage.log; then exit 1; fi
