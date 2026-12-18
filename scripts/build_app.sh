#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

echo "Building Poise (release)..."
swift build -c release --disable-sandbox --product Poise

BIN_DIR="$(swift build -c release --disable-sandbox --show-bin-path)"
BIN_PATH="$BIN_DIR/Poise"
if [[ ! -f "$BIN_PATH" ]]; then
    echo "Error: Binary not found at $BIN_PATH"
    exit 1
fi

APP_DIR="$ROOT_DIR/dist/Poise.app"
rm -rf "$APP_DIR"
mkdir -p "$APP_DIR/Contents/MacOS"
mkdir -p "$APP_DIR/Contents/Resources"

cp "$BIN_PATH" "$APP_DIR/Contents/MacOS/Poise"
chmod +x "$APP_DIR/Contents/MacOS/Poise"
cp "$ROOT_DIR/Resources/Info.plist" "$APP_DIR/Contents/Info.plist"
cp "$ROOT_DIR/Resources/AppIcon.icns" "$APP_DIR/Contents/Resources/AppIcon.icns"
cp "$ROOT_DIR/Resources/PoiseLogo.png" "$APP_DIR/Contents/Resources/PoiseLogo.png"
cp "$ROOT_DIR/Resources/MenuBarIconTemplate.png" "$APP_DIR/Contents/Resources/MenuBarIconTemplate.png"
cp "$ROOT_DIR/Resources/MenuBarIconTemplate@2x.png" "$APP_DIR/Contents/Resources/MenuBarIconTemplate@2x.png"
printf "APPL????" > "$APP_DIR/Contents/PkgInfo"

# Sign with a stable identity so macOS keeps Microphone / Screen & System Audio
# permissions across rebuilds. Ad-hoc signatures change on every build, which makes
# macOS silently drop the earlier grants. Override with POISE_SIGN_IDENTITY.
if command -v codesign >/dev/null 2>&1; then
    SIGN_IDENTITY="${POISE_SIGN_IDENTITY:-}"
    if [[ -z "$SIGN_IDENTITY" ]]; then
        SIGN_IDENTITY="$(security find-identity -v -p codesigning 2>/dev/null \
            | sed -n 's/.*"\(Apple Development: [^"]*\)".*/\1/p' | head -n 1)"
    fi
    if [[ -n "$SIGN_IDENTITY" ]]; then
        echo "Signing with: $SIGN_IDENTITY"
        codesign --force --deep --sign "$SIGN_IDENTITY" "$APP_DIR"
    else
        echo "Warning: no signing identity found; using ad-hoc. Permissions will reset on each rebuild."
        codesign --force --deep --sign - "$APP_DIR"
    fi
fi

# Install to /Applications and remove the dist copy, so Launchpad and Spotlight
# only see one Poise.app.
INSTALL_DIR="/Applications/Poise.app"
rm -rf "$INSTALL_DIR"
mv "$APP_DIR" "$INSTALL_DIR"
rmdir "$ROOT_DIR/dist" 2>/dev/null || true

echo "Installed: $INSTALL_DIR"
