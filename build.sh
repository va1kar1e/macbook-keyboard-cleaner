#!/bin/bash
# Build "Macbook Keyboard Cleaner.app" as a universal (Apple Silicon + Intel) binary.
# Needs Xcode Command Line Tools: xcode-select --install
set -e
cd "$(dirname "$0")"
APP="Macbook Keyboard Cleaner.app"
TMP="$(mktemp -d)"
rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
for ARCH in arm64 x86_64; do
  swiftc -O -swift-version 5 -target "$ARCH-apple-macos12.0" src/main.swift -o "$TMP/KeyboardCleaner-$ARCH"
done
lipo -create "$TMP"/KeyboardCleaner-* -output "$APP/Contents/MacOS/KeyboardCleaner"
rm -rf "$TMP"
cp Info.plist "$APP/Contents/Info.plist"
cp icon/AppIcon.icns "$APP/Contents/Resources/AppIcon.icns"
codesign --force --sign - "$APP"
echo "Built: $APP"
