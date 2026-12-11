#!/usr/bin/env bash
# Build Clip.app with Xcode (Release) into build/Clip.app.
set -euo pipefail

DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$DIR"

echo "🔨 Building Clip (Release) with xcodebuild..."
xcodebuild -project Clip.xcodeproj -scheme Clip -configuration Release \
    -derivedDataPath build/DerivedData -allowProvisioningUpdates build | tail -n 5

APP_BUNDLE="${DIR}/build/Clip.app"
rm -rf "$APP_BUNDLE"
cp -R build/DerivedData/Build/Products/Release/Clip.app "$APP_BUNDLE"
echo "✅ Built ${APP_BUNDLE}"
codesign -d --entitlements - "$APP_BUNDLE" 2>/dev/null | grep -A1 app-sandbox || true

if [ "${1:-}" = "--install" ]; then
    DEST="${HOME}/Applications"
    mkdir -p "$DEST"
    rm -rf "${DEST}/Clip.app"
    cp -R "$APP_BUNDLE" "${DEST}/"
    echo "🎉 Installed to ${DEST}/Clip.app"
fi

if [ "${1:-}" = "--run" ] || [ "${2:-}" = "--run" ]; then
    open "$APP_BUNDLE"
fi
