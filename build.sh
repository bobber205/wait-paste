#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
export CLANG_MODULE_CACHE_PATH="$PWD/.build/clang-cache"
swift build -c release --scratch-path .build
APP="$PWD/dist/WaitPaste.app"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources/Sounds" "$APP/Contents/Resources/MenuBarIcons"
cp .build/release/WaitPaste "$APP/Contents/MacOS/WaitPaste"
cp .build/release/WaitPasteOCRHelper "$APP/Contents/MacOS/WaitPasteOCRHelper"

# Bundle copy sounds
if [ -d "$PWD/docs/sounds" ]; then
    cp "$PWD/docs/sounds/"*.wav "$APP/Contents/Resources/Sounds/"
fi

# Bundle Nano Banana menu bar template icons
if [ -d "$PWD/docs/assets/menubar" ]; then
    cp "$PWD/docs/assets/menubar/"*.png "$APP/Contents/Resources/MenuBarIcons/"
fi

# Generate AppIcon.icns from Nano Banana icon
if [ -f "$PWD/docs/assets/icon.png" ]; then
    ICONSET="$(mktemp -d)/AppIcon.iconset"
    mkdir -p "$ICONSET"
    for size in 16 32 128 256 512; do
        sips -z $size $size "$PWD/docs/assets/icon.png" --out "$ICONSET/icon_${size}x${size}.png" >/dev/null
        double=$((size * 2))
        sips -z $double $double "$PWD/docs/assets/icon.png" --out "$ICONSET/icon_${size}x${size}@2x.png" >/dev/null
    done
    iconutil -c icns "$ICONSET" -o "$APP/Contents/Resources/AppIcon.icns"
fi

GIT_SHA=$(git rev-parse --short HEAD 2>/dev/null || echo "dev")
BUILD_DATE=$(date "+%Y-%m-%d %H:%M %Z")

cat > "$APP/Contents/Info.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
<key>CFBundleIdentifier</key><string>local.alexwait.WaitPaste</string>
<key>CFBundleDisplayName</key><string>PasteDeck</string>
<key>CFBundleName</key><string>PasteDeck</string>
<key>CFBundleExecutable</key><string>WaitPaste</string>
<key>CFBundleIconFile</key><string>AppIcon</string>
<key>CFBundlePackageType</key><string>APPL</string>
<key>CFBundleShortVersionString</key><string>0.1.38</string>
<key>CFBundleVersion</key><string>39</string>
<key>WaitPasteGitSHA</key><string>${GIT_SHA}</string>
<key>WaitPasteBuildDate</key><string>${BUILD_DATE}</string>
<key>LSMinimumSystemVersion</key><string>14.0</string>
<key>LSUIElement</key><true/>
<key>NSHighResolutionCapable</key><true/>
</dict></plist>
PLIST
plutil -lint "$APP/Contents/Info.plist"
SIGN_IDENTITY="-"
if security find-identity -v -p codesigning 2>/dev/null | grep -q '"WaitPaste Dev"'; then
    SIGN_IDENTITY="WaitPaste Dev"
fi
codesign --force --sign "$SIGN_IDENTITY" "$APP/Contents/MacOS/WaitPasteOCRHelper"
codesign --force --sign "$SIGN_IDENTITY" "$APP"
echo "Built: $APP (signed with $SIGN_IDENTITY)"
