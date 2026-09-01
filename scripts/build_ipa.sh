#!/usr/bin/env bash
# Build Finvanso IPA tanpa codesign, siap untuk AltStore sideload.
# Output: dist/Finvanso.ipa

set -e

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

echo "==> Cleaning previous build..."
flutter clean
flutter pub get

echo "==> Building iOS release (no codesign)..."
flutter build ios --release --no-codesign

BUILD_DIR="$ROOT/build/ios/iphoneos"
if [ ! -d "$BUILD_DIR/Runner.app" ]; then
  echo "ERROR: Runner.app not found at $BUILD_DIR"
  exit 1
fi

echo "==> Packaging IPA..."
DIST_DIR="$ROOT/dist"
mkdir -p "$DIST_DIR"
rm -rf "$DIST_DIR/Payload" "$DIST_DIR/Finvanso.ipa"

mkdir "$DIST_DIR/Payload"
cp -R "$BUILD_DIR/Runner.app" "$DIST_DIR/Payload/"

cd "$DIST_DIR"
zip -qr "Finvanso.ipa" Payload
rm -rf Payload

echo ""
echo "✓ Built: $DIST_DIR/Finvanso.ipa"
echo ""
echo "Next steps:"
echo "  1. Buka AltStore di iPhone"
echo "  2. Tab 'My Apps' → tap '+' di pojok kiri atas"
echo "  3. Pilih file Finvanso.ipa (transfer via AirDrop, iCloud Drive, atau drag ke AltServer)"
echo "  4. AltStore akan install otomatis"
