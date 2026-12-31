#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
app="$(find build/ios/iphoneos -maxdepth 1 -type d -name '*.app' -print -quit)"
[[ -n "$app" && -d "$app" ]] || { echo "Run the iOS release build first." >&2; exit 1; }
for extension in HiddifyPacketTunnel HiddifyWidget; do
  [[ -d "$app/PlugIns/$extension.appex" ]] || { echo "Missing $extension.appex" >&2; exit 1; }
done
mkdir -p out
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
mkdir "$tmp/Payload"
ditto "$app" "$tmp/Payload/$(basename "$app")"
ditto -c -k --keepParent "$tmp/Payload" "$PWD/out/AEXVA-iOS-unsigned.ipa"
unzip -tq out/AEXVA-iOS-unsigned.ipa
echo "out/AEXVA-iOS-unsigned.ipa"
