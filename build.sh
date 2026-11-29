#!/bin/zsh
# Builds "build/Low Note.app". Needs the Xcode Command Line Tools.
set -e
cd "$(dirname "$0")"
VERSION="$(cat VERSION)"
APP="build/Low Note.app"

rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
cp Assets/AppIcon.icns "$APP/Contents/Resources/AppIcon.icns"
swiftc -O Sources/BatteryProtocol.swift Sources/LowBatteryAlert.swift Sources/MenuBarIcon.swift Sources/main.swift -o "$APP/Contents/MacOS/LowNote"

cat > "$APP/Contents/Info.plist" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
<key>CFBundleIdentifier</key><string>io.github.gui-uxdoccom.low-note</string>
<key>CFBundleName</key><string>Low Note</string>
<key>CFBundleExecutable</key><string>LowNote</string>
<key>CFBundleIconFile</key><string>AppIcon</string>
<key>CFBundlePackageType</key><string>APPL</string>
<key>CFBundleShortVersionString</key><string>$VERSION</string>
<key>CFBundleVersion</key><string>$VERSION</string>
<key>LSMinimumSystemVersion</key><string>12.0</string>
<key>LSUIElement</key><true/>
<key>NSBluetoothAlwaysUsageDescription</key><string>Low Note connects to your JBL speaker for about a second at a time to read its battery level.</string>
</dict></plist>
EOF

# Ad-hoc signature: enough to run on the Mac that built it.
# The explicit requirement ties the app's identity to its bundle ID instead of
# to this exact build, so macOS keeps the Bluetooth and notification
# permissions when the app is rebuilt.
codesign -s - -f -r='designated => identifier "io.github.gui-uxdoccom.low-note"' "$APP"
echo "Built $APP (version $VERSION)"
