#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
app=build/macos/Build/Products/Release/Hiddify.app
test -d "$app"
mkdir -p out
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
ditto "$app" "$tmp/Hiddify.app"
ln -s /Applications "$tmp/Applications"
hdiutil create -volname AEXVA -srcfolder "$tmp" -format UDZO -ov "$PWD/out/AEXVA-macOS.dmg"
hdiutil verify out/AEXVA-macOS.dmg
