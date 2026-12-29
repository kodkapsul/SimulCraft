#!/bin/sh
set -eu

ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/../.." && pwd)
VERSION=${1:-}
CONFIGURATION=${2:-release}
BINARY="$ROOT/target/$CONFIGURATION/simulcraft"

if [ -z "$VERSION" ]; then
  VERSION=$(sed -n '/^\[workspace.package\]/,/^\[/s/^version = "\(.*\)"/\1/p' "$ROOT/Cargo.toml" | head -n 1)
fi
if [ ! -x "$BINARY" ]; then
  echo "Missing $BINARY. Build it with: cargo build -p simulcraft --$CONFIGURATION" >&2
  exit 1
fi

OUT="$ROOT/release-assets"
STAGE="$ROOT/target/package-deb"
PKG="$STAGE/DEBIAN"
rm -rf "$STAGE"
mkdir -p \
  "$PKG" \
  "$STAGE/opt/simulcraft" \
  "$STAGE/usr/bin" \
  "$STAGE/usr/share/applications" \
  "$STAGE/usr/share/icons/hicolor/256x256/apps" \
  "$STAGE/usr/share/mime/packages"

install -m 0755 "$BINARY" "$STAGE/opt/simulcraft/simulcraft"
ln -s /opt/simulcraft/simulcraft "$STAGE/usr/bin/simulcraft"
install -m 0644 "$ROOT/COPYING" "$STAGE/opt/simulcraft/COPYING"
install -m 0644 "$ROOT/resources/simulcraft.desktop" "$STAGE/usr/share/applications/simulcraft.desktop"
install -m 0644 "$ROOT/resources/icons/simulcraft.png" \
  "$STAGE/usr/share/icons/hicolor/256x256/apps/simulcraft.png"
install -m 0644 "$ROOT/resources/simulcraft-mime.xml" \
  "$STAGE/usr/share/mime/packages/simulcraft.xml"

cat > "$PKG/control" <<EOF
Package: simulcraft
Version: $VERSION
Section: electronics
Priority: optional
Architecture: amd64
Depends: libc6, libgcc-s1, libstdc++6, libasound2 | libasound2t64, libudev1, libvulkan1
Maintainer: SimulCraft <noreply@github.com>
Homepage: https://github.com/kodkapsul/SimulCraft
Description: SimulIDE-based circuit simulator written in Rust
 SimulCraft is an egui/wgpu circuit capture and simulation application.
EOF

mkdir -p "$OUT"
dpkg-deb --build --root-owner-group "$STAGE" "$OUT/simulcraft_${VERSION}_amd64.deb"
