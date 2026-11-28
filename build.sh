#!/bin/zsh
# WHAT: compiles Sources/main.swift into build/BudsMicSwitcher.app. WHY: a plain swiftc call keeps the project free of Xcode project files.
set -euo pipefail
cd "$(dirname "$0")"

APP=build/BudsMicSwitcher.app
rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
# WHY: the icon Finder shows for the app (made from branding/logo.svg by branding/make-icon.sh).
cp Assets/AppIcon.icns "$APP/Contents/Resources/AppIcon.icns"

swiftc -O -swift-version 5 Sources/main.swift -o "$APP/Contents/MacOS/BudsMicSwitcher"

# WHY LSUIElement: makes it a menu-bar-only app with no Dock icon.
cat > "$APP/Contents/Info.plist" <<'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>CFBundleIdentifier</key><string>io.yashura.budsmicswitcher</string>
  <key>CFBundleName</key><string>BudsMicSwitcher</string>
  <key>CFBundleExecutable</key><string>BudsMicSwitcher</string>
  <key>CFBundlePackageType</key><string>APPL</string>
  <key>CFBundleVersion</key><string>1</string>
  <key>CFBundleShortVersionString</key><string>1.0.0</string>
  <key>CFBundleIconFile</key><string>AppIcon</string>
  <key>NSHumanReadableCopyright</key><string>© 2026 YASHURA. MIT License.</string>
  <key>LSMinimumSystemVersion</key><string>14.2</string>
  <key>LSUIElement</key><true/>
</dict>
</plist>
PLIST

# WHY ad-hoc signing: Apple Silicon refuses to run unsigned binaries; "-" signs it for this Mac only. WHY "--options runtime": turns on the Hardened Runtime, which stops other code from being injected into the app while it runs.
codesign --force --sign - --options runtime "$APP"
echo "Built $APP"
