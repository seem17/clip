#!/usr/bin/env bash
# Builds a signed, sandboxed, universal Clip.app and wraps it in a .pkg
# ready to upload to App Store Connect (with Transporter or `xcrun altool`).
#
# Required environment variables:
#   TEAM_ID        Your 10-character Apple Developer Team ID
#   BUNDLE_ID      The bundle ID registered for Clip in your developer account
#   PROFILE        Path to the Mac App Store provisioning profile (.provisionprofile)
# Optional:
#   APP_SIGN_IDENTITY  default: "Apple Distribution"
#   PKG_SIGN_IDENTITY  default: "3rd Party Mac Developer Installer"
#   VERSION            default: CFBundleShortVersionString in Info.plist
#   BUILD_NUMBER       default: CFBundleVersion in Info.plist (must increase on every upload)
set -euo pipefail

DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$DIR"

: "${TEAM_ID:?Set TEAM_ID to your Apple Developer Team ID}"
: "${BUNDLE_ID:?Set BUNDLE_ID to the bundle ID registered in your developer account}"
: "${PROFILE:?Set PROFILE to the path of your Mac App Store provisioning profile}"
APP_SIGN_IDENTITY="${APP_SIGN_IDENTITY:-Apple Distribution}"
PKG_SIGN_IDENTITY="${PKG_SIGN_IDENTITY:-3rd Party Mac Developer Installer}"

PLIST_SRC="Sources/Clip/Resources/Info.plist"
VERSION="${VERSION:-$(/usr/libexec/PlistBuddy -c 'Print :CFBundleShortVersionString' "$PLIST_SRC")}"
BUILD_NUMBER="${BUILD_NUMBER:-$(/usr/libexec/PlistBuddy -c 'Print :CFBundleVersion' "$PLIST_SRC")}"

APP_NAME="Clip"
OUT="${DIR}/build/appstore"
APP_BUNDLE="${OUT}/${APP_NAME}.app"
CONTENTS="${APP_BUNDLE}/Contents"

echo "🔨 Building universal (arm64 + x86_64) release binary..."
swift build -c release --arch arm64 --arch x86_64
BIN_DIR="$(swift build -c release --arch arm64 --arch x86_64 --show-bin-path)"

echo "📦 Assembling ${APP_NAME}.app..."
rm -rf "$OUT"
mkdir -p "${CONTENTS}/MacOS" "${CONTENTS}/Resources"
cp "${BIN_DIR}/${APP_NAME}" "${CONTENTS}/MacOS/${APP_NAME}"
cp "$PLIST_SRC" "${CONTENTS}/Info.plist"
cp Sources/Clip/Resources/AppIcon.icns "${CONTENTS}/Resources/AppIcon.icns"
cp Sources/Clip/Resources/PrivacyInfo.xcprivacy "${CONTENTS}/Resources/PrivacyInfo.xcprivacy"
cp "$PROFILE" "${CONTENTS}/embedded.provisionprofile"

/usr/libexec/PlistBuddy -c "Set :CFBundleIdentifier ${BUNDLE_ID}" "${CONTENTS}/Info.plist"
/usr/libexec/PlistBuddy -c "Set :CFBundleShortVersionString ${VERSION}" "${CONTENTS}/Info.plist"
/usr/libexec/PlistBuddy -c "Set :CFBundleVersion ${BUILD_NUMBER}" "${CONTENTS}/Info.plist"

ENTITLEMENTS="${OUT}/Clip.entitlements"
sed -e "s/\$(TEAM_ID)/${TEAM_ID}/g" -e "s/\$(BUNDLE_ID)/${BUNDLE_ID}/g" \
    Sources/Clip/Resources/Clip.entitlements > "$ENTITLEMENTS"

echo "🔏 Signing with \"${APP_SIGN_IDENTITY}\" (sandboxed, hardened runtime)..."
codesign --force --timestamp --options runtime \
    --entitlements "$ENTITLEMENTS" \
    --sign "$APP_SIGN_IDENTITY" "$APP_BUNDLE"
codesign --verify --strict --verbose=2 "$APP_BUNDLE"

PKG="${OUT}/${APP_NAME}-${VERSION}-${BUILD_NUMBER}.pkg"
echo "📮 Building installer package..."
productbuild --component "$APP_BUNDLE" /Applications \
    --sign "$PKG_SIGN_IDENTITY" "$PKG"

echo "✅ Ready to upload: ${PKG}"
echo "   Upload with the Transporter app, or:"
echo "   xcrun altool --upload-app -f \"${PKG}\" -t macos --apiKey <KEY_ID> --apiIssuer <ISSUER_ID>"
