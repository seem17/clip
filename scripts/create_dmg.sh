#!/usr/bin/env bash
# Builds build/Clip-<version>.dmg with a drag-to-Applications layout.
#
# For a release other Macs will open without a Gatekeeper warning, set both:
#   SIGN_IDENTITY   "Developer ID Application: Your Name (TEAMID)"
#   NOTARY_PROFILE  a notarytool keychain profile, created once with:
#                   xcrun notarytool store-credentials <profile> \
#                       --apple-id <id> --team-id <TEAMID> --password <app-specific password>
set -euo pipefail

DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$DIR"

SIGN_IDENTITY="${SIGN_IDENTITY:-}"
NOTARY_PROFILE="${NOTARY_PROFILE:-}"

if [ -n "$NOTARY_PROFILE" ] && [ -z "$SIGN_IDENTITY" ]; then
    echo "error: NOTARY_PROFILE needs SIGN_IDENTITY (a Developer ID Application certificate)." >&2
    exit 1
fi

./scripts/build_app.sh

APP_NAME="Clip"
VERSION="$(/usr/libexec/PlistBuddy -c 'Print :CFBundleShortVersionString' "build/${APP_NAME}.app/Contents/Info.plist")"
STAGING_DIR="${DIR}/build/dmg_staging"
OUTPUT_DMG="${DIR}/build/${APP_NAME}-${VERSION}.dmg"

echo "📦 Creating DMG package..."
rm -rf "$STAGING_DIR" "$OUTPUT_DMG"
mkdir -p "$STAGING_DIR"
cp -R "${DIR}/build/${APP_NAME}.app" "$STAGING_DIR/"
ln -s /Applications "$STAGING_DIR/Applications"

echo "💿 Generating disk image: ${OUTPUT_DMG}..."
hdiutil create -volname "${APP_NAME} ${VERSION}" -srcfolder "$STAGING_DIR" -ov -format UDZO "$OUTPUT_DMG"
rm -rf "$STAGING_DIR"

if [ -n "$SIGN_IDENTITY" ]; then
    echo "🔏 Signing disk image..."
    codesign --force --timestamp --sign "$SIGN_IDENTITY" "$OUTPUT_DMG"
fi

if [ -n "$NOTARY_PROFILE" ]; then
    echo "📨 Submitting to Apple notary service (usually a few minutes)..."
    xcrun notarytool submit "$OUTPUT_DMG" --keychain-profile "$NOTARY_PROFILE" --wait
    xcrun stapler staple "$OUTPUT_DMG"
    spctl --assess --type open --context context:primary-signature --verbose "$OUTPUT_DMG"
    echo "✅ Notarized: ${OUTPUT_DMG}"
else
    echo "✅ Done: ${OUTPUT_DMG}"
    echo "⚠️  Not notarized: other Macs will block it until the user approves it in"
    echo "   System Settings › Privacy & Security. See README › Releasing."
fi
