#!/usr/bin/env bash
# Archive Clip and export a signed Mac App Store .pkg into build/export.
#
#   ./scripts/archive_appstore.sh            build the .pkg, upload nothing
#   ./scripts/archive_appstore.sh --upload   also send it to App Store Connect
#
# Signing uses the certificates and the "Clip Mac App Store" profile installed on
# this Mac (Config/ExportOptions-AppStore.plist), so it needs no Xcode account.
# --upload needs an App Store Connect API key in ~/.appstoreconnect/private_keys:
#   ASC_KEY_ID, ASC_ISSUER_ID
set -euo pipefail

DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$DIR"

UPLOAD=0
case "${1:-}" in
    "") ;;
    --upload)
        UPLOAD=1
        : "${ASC_KEY_ID:?Set ASC_KEY_ID to your App Store Connect API key ID}"
        : "${ASC_ISSUER_ID:?Set ASC_ISSUER_ID to your App Store Connect issuer ID}"
        ;;
    *) echo "Unknown option: $1" >&2; exit 2 ;;
esac

ARCHIVE="build/Clip.xcarchive"
rm -rf "$ARCHIVE" build/export

xcodebuild -project Clip.xcodeproj -scheme Clip -configuration Release \
    -destination "generic/platform=macOS" -archivePath "$ARCHIVE" archive

xcodebuild -exportArchive -archivePath "$ARCHIVE" \
    -exportOptionsPlist Config/ExportOptions-AppStore.plist \
    -exportPath build/export

PKG="build/export/Clip.pkg"
[ -f "$PKG" ] || { echo "error: no package at $PKG" >&2; exit 1; }
BUILD="$(/usr/libexec/PlistBuddy -c 'Print :ApplicationProperties:CFBundleVersion' "$ARCHIVE/Info.plist")"
echo "✅ Exported ${PKG} (build ${BUILD})"

if [ "$UPLOAD" = 1 ]; then
    echo "📨 Uploading to App Store Connect..."
    xcrun altool --upload-app --type macos --file "$PKG" \
        --apiKey "$ASC_KEY_ID" --apiIssuer "$ASC_ISSUER_ID"
    echo "The next upload needs CURRENT_PROJECT_VERSION above ${BUILD}."
fi
