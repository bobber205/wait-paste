#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"

./build.sh

APP="$PWD/dist/WaitPaste.app"
DMG="$PWD/dist/WaitPaste.dmg"
RW_DMG="$PWD/dist/WaitPaste-rw.dmg"
BG="$PWD/docs/assets/dmg-background.png"
VOL_NAME="WaitPaste"

hdiutil detach "/Volumes/$VOL_NAME" -force 2>/dev/null || true
rm -f "$DMG" "$RW_DMG"

STAGE="$(mktemp -d)"
trap 'rm -rf "$STAGE" "$RW_DMG"' EXIT

cp -R "$APP" "$STAGE/WaitPaste.app"
ln -s /Applications "$STAGE/Applications"
cat > "$STAGE/Open Privacy & Security.webloc" <<'WEBLOC'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
<key>URL</key><string>x-apple.systempreferences:com.apple.preference.security?General</string>
</dict></plist>
WEBLOC
if [ -f "$BG" ]; then
    mkdir -p "$STAGE/.background"
    cp "$BG" "$STAGE/.background/background.png"
fi

hdiutil create \
    -volname "$VOL_NAME" \
    -srcfolder "$STAGE" \
    -ov \
    -format UDRW \
    "$RW_DMG"

DEVICE=$(hdiutil attach -readwrite -noverify -noautoopen "$RW_DMG" | awk 'NR==1{print $1}')
sleep 1

osascript <<OSA
tell application "Finder"
    tell disk "$VOL_NAME"
        open
        set current view of container window to icon view
        set toolbar visible of container window to false
        set statusbar visible of container window to false
        set the bounds of container window to {200, 120, 860, 560}
        set viewOptions to the icon view options of container window
        set arrangement of viewOptions to not arranged
        set icon size of viewOptions to 112
        set text size of viewOptions to 13
        try
            set background picture of viewOptions to file ".background:background.png"
        end try
        set position of item "WaitPaste.app" of container window to {175, 220}
        set position of item "Applications" of container window to {485, 220}
        set position of item "Open Privacy & Security.webloc" of container window to {330, 345}
        close
        open
        update without registering applications
        delay 1
        close
    end tell
end tell
OSA

sync
hdiutil detach "$DEVICE" -force
hdiutil convert "$RW_DMG" -format UDZO -imagekey zlib-level=9 -o "$DMG"
echo "Built DMG: $DMG"
