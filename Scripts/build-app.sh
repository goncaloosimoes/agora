#!/bin/zsh
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
CONFIGURATION="${1:-debug}"
APP_NAME="Agora"
APP_DIR="$ROOT_DIR/dist/$APP_NAME.app"
INFO_PLIST="$ROOT_DIR/Support/Info.plist"
UNIVERSAL="${UNIVERSAL:-0}"

VERSION="${VERSION:-$(/usr/libexec/PlistBuddy -c "Print :CFBundleShortVersionString" "$INFO_PLIST")}"
BUILD_NUMBER="${BUILD_NUMBER:-$(/usr/libexec/PlistBuddy -c "Print :CFBundleVersion" "$INFO_PLIST")}"

cd "$ROOT_DIR"

if [[ "$UNIVERSAL" == "1" ]]; then
    ARM_BIN_PATH="$(swift build -c "$CONFIGURATION" --arch arm64 --show-bin-path)"
    INTEL_BIN_PATH="$(swift build -c "$CONFIGURATION" --arch x86_64 --show-bin-path)"

    swift build -c "$CONFIGURATION" --arch arm64 --product "$APP_NAME"
    swift build -c "$CONFIGURATION" --arch x86_64 --product "$APP_NAME"
else
    HOST_BIN_PATH="$(swift build -c "$CONFIGURATION" --show-bin-path)"
    swift build -c "$CONFIGURATION" --product "$APP_NAME"
fi

rm -rf "$APP_DIR"
mkdir -p "$APP_DIR/Contents/MacOS" "$APP_DIR/Contents/Resources"

if [[ "$UNIVERSAL" == "1" ]]; then
    lipo -create \
        "$ARM_BIN_PATH/$APP_NAME" \
        "$INTEL_BIN_PATH/$APP_NAME" \
        -output "$APP_DIR/Contents/MacOS/$APP_NAME"
else
    cp "$HOST_BIN_PATH/$APP_NAME" "$APP_DIR/Contents/MacOS/$APP_NAME"
fi

cp "$INFO_PLIST" "$APP_DIR/Contents/Info.plist"
/usr/libexec/PlistBuddy -c "Set :CFBundleShortVersionString $VERSION" "$APP_DIR/Contents/Info.plist"
/usr/libexec/PlistBuddy -c "Set :CFBundleVersion $BUILD_NUMBER" "$APP_DIR/Contents/Info.plist"

if [[ -d "$ROOT_DIR/Support/Resources" ]]; then
    cp -R "$ROOT_DIR/Support/Resources/." "$APP_DIR/Contents/Resources/"
fi

if command -v codesign >/dev/null 2>&1; then
    codesign --force --options runtime --sign - "$APP_DIR" >/dev/null 2>&1 || true
fi

if [[ "$UNIVERSAL" == "1" ]]; then
    echo "Architectures: $(lipo -archs "$APP_DIR/Contents/MacOS/$APP_NAME")"
fi

echo "Built $APP_DIR (version $VERSION, build $BUILD_NUMBER)"
