#!/bin/zsh
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
APP_DIR="$ROOT/App"
KS="$ROOT/Vendor/KeyboardShortcuts"
OUT="$APP_DIR/.build"
APP="$ROOT/TinyTwo.app"
SDK="$(xcrun --show-sdk-path)"

mkdir -p "$OUT"

KS_SRCS=("$KS/BundleModule.swift")
while IFS= read -r file; do
  KS_SRCS+=("$file")
done < <(find "$KS/Sources" -name '*.swift' | sort)

swiftc -parse-as-library -emit-module -emit-library -static \
  -module-name KeyboardShortcuts \
  -swift-version 5 \
  -target arm64-apple-macosx13.0 \
  -sdk "$SDK" \
  -framework AppKit -framework Carbon -framework SwiftUI -framework Combine \
  "${KS_SRCS[@]}" \
  -o "$OUT/libKeyboardShortcuts.a" \
  -emit-module-path "$OUT/KeyboardShortcuts.swiftmodule"

APP_SRCS=()
while IFS= read -r file; do
  APP_SRCS+=("$file")
done < <(find "$APP_DIR/Sources" -name '*.swift' | sort)

swiftc -swift-version 5 \
  -target arm64-apple-macosx13.0 \
  -sdk "$SDK" \
  -I "$OUT" \
  -L "$OUT" \
  -lKeyboardShortcuts \
  -framework AppKit -framework ApplicationServices -framework Carbon \
  -framework SwiftUI -framework ServiceManagement -framework Combine \
  "${APP_SRCS[@]}" \
  -o "$OUT/TinyTwo"

rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources/KeyboardShortcuts.bundle/Contents/Resources"
cp "$APP_DIR/Info.plist" "$APP/Contents/Info.plist"
if [ -n "${TINYTWO_VERSION:-}" ]; then
  /usr/libexec/PlistBuddy -c "Set :CFBundleShortVersionString ${TINYTWO_VERSION}" "$APP/Contents/Info.plist"
fi
if [ -n "${TINYTWO_BUILD:-}" ]; then
  /usr/libexec/PlistBuddy -c "Set :CFBundleVersion ${TINYTWO_BUILD}" "$APP/Contents/Info.plist"
fi
cp "$OUT/TinyTwo" "$APP/Contents/MacOS/TinyTwo"
chmod +x "$APP/Contents/MacOS/TinyTwo"

LOGO="$ROOT/docs/logo.png"
ICONSET="$OUT/AppIcon.iconset"
if [ ! -f "$LOGO" ]; then
  echo "Missing official logo: $LOGO" >&2
  exit 1
fi
rm -rf "$ICONSET"
mkdir -p "$ICONSET"
for size in 16 32 128 256 512; do
  sips -z "$size" "$size" "$LOGO" --out "$ICONSET/icon_${size}x${size}.png" >/dev/null
  double=$((size * 2))
  sips -z "$double" "$double" "$LOGO" --out "$ICONSET/icon_${size}x${size}@2x.png" >/dev/null
done
iconutil --convert icns --output "$OUT/AppIcon.icns" "$ICONSET"
cp "$OUT/AppIcon.icns" "$APP/Contents/Resources/AppIcon.icns"

# Localization bundle used by KeyboardShortcuts.
mkdir -p "$APP/Contents/Resources/KeyboardShortcuts.bundle/Contents"
cat > "$APP/Contents/Resources/KeyboardShortcuts.bundle/Contents/Info.plist" <<'EOF'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>CFBundleIdentifier</key>
  <string>fr.tinytwo.keyboardshortcuts</string>
  <key>CFBundleName</key>
  <string>KeyboardShortcuts</string>
  <key>CFBundlePackageType</key>
  <string>BNDL</string>
</dict>
</plist>
EOF
cp -R "$KS/Sources/Localization/en.lproj" "$APP/Contents/Resources/KeyboardShortcuts.bundle/Contents/Resources/"

IDENTITY="${SIGNING_IDENTITY:-TinyTwo Local Code Signing}"
if [ -n "${KEYCHAIN_PATH:-}" ]; then
  if ! security find-identity -v -p codesigning "$KEYCHAIN_PATH" | grep -q "$IDENTITY"; then
    echo "Missing signing identity in keychain: $IDENTITY" >&2
    exit 1
  fi
  codesign --force --sign "$IDENTITY" --keychain "$KEYCHAIN_PATH" --identifier fr.tinytwo.app "$APP"
else
  if ! security find-identity -v -p codesigning | grep -q "$IDENTITY"; then
    echo "Missing trusted signing identity: $IDENTITY" >&2
    exit 1
  fi
  codesign --force --sign "$IDENTITY" --identifier fr.tinytwo.app "$APP"
fi
echo "Built $APP"
codesign -dv "$APP"
codesign -d -r- "$APP"
