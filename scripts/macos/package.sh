#!/bin/sh
set -eu

ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/../.." && pwd)
VERSION=${1:-}
CONFIGURATION=${2:-release}
TARGET_DIR=${3:-"$ROOT/target/aarch64-apple-darwin/$CONFIGURATION"}
BINARY="$TARGET_DIR/simulcraft"
APP="$ROOT/target/package-macos/SimulCraft.app"
OUT="$ROOT/release-assets"
DMG="$OUT/SimulCraft-${VERSION}-macos-apple-silicon.dmg"

if [ -z "$VERSION" ]; then
  VERSION=$(sed -n '/^\[workspace.package\]/,/^\[/s/^version = "\(.*\)"/\1/p' "$ROOT/Cargo.toml" | head -n 1)
  DMG="$OUT/SimulCraft-${VERSION}-macos-apple-silicon.dmg"
fi
if [ ! -x "$BINARY" ]; then
  echo "Missing $BINARY. Build the aarch64-apple-darwin target first." >&2
  exit 1
fi

rm -rf "$ROOT/target/package-macos" "$OUT/SimulCraft-${VERSION}-macos-apple-silicon.dmg"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
install -m 0755 "$BINARY" "$APP/Contents/MacOS/simulcraft"
install -m 0644 "$ROOT/resources/icons/simulcraft.icns" "$APP/Contents/Resources/simulcraft.icns"

cat > "$APP/Contents/Info.plist" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>CFBundleDisplayName</key><string>SimulCraft</string>
  <key>CFBundleExecutable</key><string>simulcraft</string>
  <key>CFBundleIconFile</key><string>simulcraft</string>
  <key>CFBundleIdentifier</key><string>org.simulcraft.app</string>
  <key>CFBundleName</key><string>SimulCraft</string>
  <key>CFBundlePackageType</key><string>APPL</string>
  <key>CFBundleShortVersionString</key><string>$VERSION</string>
  <key>CFBundleVersion</key><string>$VERSION</string>
  <key>LSMinimumSystemVersion</key><string>12.0</string>
  <key>NSHighResolutionCapable</key><true/>
</dict>
</plist>
EOF

mkdir -p "$OUT"
hdiutil create \
  -volname "SimulCraft" \
  -srcfolder "$APP" \
  -ov \
  -format UDZO \
  "$DMG"
