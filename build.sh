#!/bin/bash
# Build "Macbook Keyboard Cleaner.app" (needs Xcode Command Line Tools: xcode-select --install)
set -e
cd "$(dirname "$0")"
APP="Macbook Keyboard Cleaner.app"
rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
swiftc -O -swift-version 5 src/main.swift -o "$APP/Contents/MacOS/KeyboardCleaner"
cp Info.plist "$APP/Contents/Info.plist"
cp icon/AppIcon.icns "$APP/Contents/Resources/AppIcon.icns"
codesign --force --sign - "$APP"
echo "Built: $APP"
