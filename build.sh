#!/bin/zsh
# Builds Splits.app into ./build. With --install, also copies it to /Applications (or $DEST_DIR) and opens it.
set -euo pipefail
cd "$(dirname "$0")"

# Command Line Tools alone may lack the SwiftUI macro plugin on newer macOS SDKs; prefer Xcode when available.
if [[ -z "${DEVELOPER_DIR:-}" && -d "/Applications/Xcode.app/Contents/Developer" ]]; then
  export DEVELOPER_DIR="/Applications/Xcode.app/Contents/Developer"
fi

APP="build/Splits.app"
BUILD_NUM="$(git rev-list --count HEAD 2>/dev/null || echo 1)"

rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
cp "Resources/AppIcon.icns" "$APP/Contents/Resources/"
cat > "$APP/Contents/Info.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
<key>CFBundleName</key><string>Splits</string>
<key>CFBundleIdentifier</key><string>com.ybz.splits</string>
<key>CFBundleExecutable</key><string>Splits</string>
<key>CFBundlePackageType</key><string>APPL</string>
<key>CFBundleShortVersionString</key><string>0.1.0</string>
<key>CFBundleVersion</key><string>${BUILD_NUM}</string>
<key>CFBundleLocalizations</key>
<array>
  <string>en</string>
  <string>zh-Hans</string>
  <string>zh-Hant</string>
  <string>ja</string>
  <string>pt</string>
</array>
<key>LSMinimumSystemVersion</key><string>14.0</string>
<key>LSUIElement</key><true/>
<key>CFBundleIconFile</key><string>AppIcon</string>
</dict></plist>
PLIST

xcrun swiftc -O -swift-version 6 -parse-as-library -import-objc-header Sources/VirtualDisplay.h Sources/*.swift -o "$APP/Contents/MacOS/Splits"

# Signing: macOS ties the Screen Recording and Accessibility permissions to the app's designated
# requirement. With a local identity named "Splits Local Signing" (or $SIGN_ID) in your login
# keychain, that requirement stays stable across rebuilds so permissions survive. Without it,
# fall back to an ad-hoc signature.
SIGN_ID="${SIGN_ID:-Splits Local Signing}"
if security find-identity -p codesigning 2>/dev/null | grep -q "\"$SIGN_ID\""; then
  codesign -s "$SIGN_ID" --force -i com.ybz.splits "$APP"
else
  echo "Note: no \"$SIGN_ID\" identity found; signing ad-hoc (permissions reset on each rebuild)."
  codesign -s - --force "$APP"
fi
echo "Built $APP (build $BUILD_NUM)"

if [[ "${1:-}" == "--install" ]]; then
  pkill -f "/Splits.app/Contents/MacOS/Splits" || true
  for _ in {1..30}; do
    pgrep -f "/Splits.app/Contents/MacOS/Splits" >/dev/null 2>&1 || break
    sleep 0.1
  done
  DEST_DIR="${DEST_DIR:-/Applications}"
  rm -rf "$DEST_DIR/Splits.app"
  cp -R "$APP" "$DEST_DIR/"
  open "$DEST_DIR/Splits.app"
  echo "Installed $DEST_DIR/Splits.app"
fi
