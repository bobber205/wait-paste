#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"

./build.sh

APP="$PWD/dist/WaitPaste.app"
DMG="$PWD/dist/WaitPaste.dmg"
STAGE="$(mktemp -d)"
trap 'rm -rf "$STAGE"' EXIT

cp -R "$APP" "$STAGE/WaitPaste.app"
ln -s /Applications "$STAGE/Applications"

rm -f "$DMG"
hdiutil create \
    -volname "WaitPaste" \
    -srcfolder "$STAGE" \
    -ov \
    -format UDZO \
    "$DMG"

echo "Built DMG: $DMG"
