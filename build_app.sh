#!/bin/bash
set -e

echo "==> Building WaterBuddy (Release)..."
swift build -c release

APP_NAME="WaterBuddy.app"
BIN_NAME="WaterBuddy"
CONTENTS="$APP_NAME/Contents"
MACOS="$CONTENTS/MacOS"
RESOURCES="$CONTENTS/Resources"

echo "==> Cleaning old bundle..."
rm -rf "$APP_NAME"

echo "==> Creating bundle structure..."
mkdir -p "$MACOS"
mkdir -p "$RESOURCES"

echo "==> Copying binary..."
cp ".build/release/$BIN_NAME" "$MACOS/"

echo "==> Copying resources..."
cp Sources/WaterBuddy/Resources/*.png "$RESOURCES/"

echo "==> Generating Info.plist..."
cat <<EOF > "$CONTENTS/Info.plist"
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleIdentifier</key>
    <string>com.bipulkumar.waterbuddy</string>
    <key>CFBundleName</key>
    <string>WaterBuddy</string>
    <key>CFBundleExecutable</key>
    <string>WaterBuddy</string>
    <key>CFBundleVersion</key>
    <string>1.0</string>
    <key>CFBundleShortVersionString</key>
    <string>1.0</string>
    <key>LSUIElement</key>
    <true/>
    <key>NSHumanReadableCopyright</key>
    <string>© 2026 Bipul Kumar</string>
</dict>
</plist>
EOF

echo "==> Done! App bundle $APP_NAME created."
codesign --force --deep -s - "$APP_NAME"
