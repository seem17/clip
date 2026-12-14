#!/usr/bin/env bash
# Builds build/Clip.app with Xcode: a universal (Apple silicon + Intel) Release bundle.
#
#   ./scripts/build_app.sh [--install] [--run]
#
# Signing, in order of preference:
#   SIGN_IDENTITY set       "Developer ID Application: …", for a build you can
#                           distribute outside the App Store (see create_dmg.sh)
#   DEVELOPMENT_TEAM set    automatic signing (Config/Signing.xcconfig)
#   neither                 ad hoc, which only suits your own Mac
set -euo pipefail

DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$DIR"

BUNDLE_ID="com.seem.clip"
SIGN_IDENTITY="${SIGN_IDENTITY:-}"

INSTALL=0
RUN=0
for arg in "$@"; do
    case "$arg" in
        --install) INSTALL=1 ;;
        --run) RUN=1 ;;
        *) echo "Unknown option: $arg" >&2; exit 2 ;;
    esac
done

XCODE_ARGS=(-project Clip.xcodeproj -scheme Clip -configuration Release
    -destination "generic/platform=macOS" -derivedDataPath build/DerivedData)
TEAM="$(xcodebuild "${XCODE_ARGS[@]}" -showBuildSettings 2>/dev/null \
    | awk '$1 == "DEVELOPMENT_TEAM" { print $3 }')"

# Xcode only accepts a certificate together with a team, so builds without one
# come out ad hoc and the finished bundle is signed below.
if [ -z "$SIGN_IDENTITY" ] && [ -n "$TEAM" ]; then
    RESIGN=0
    SIGN_ARGS=(-allowProvisioningUpdates)
else
    RESIGN=1
    SIGN_ARGS=(CODE_SIGN_STYLE=Manual CODE_SIGN_IDENTITY=-)
fi

echo "🔨 Building Clip (Release) with xcodebuild..."
xcodebuild "${XCODE_ARGS[@]}" "${SIGN_ARGS[@]}" build | tail -n 5

APP_BUNDLE="${DIR}/build/Clip.app"
rm -rf "$APP_BUNDLE"
cp -R build/DerivedData/Build/Products/Release/Clip.app "$APP_BUNDLE"

SIGN=(codesign --force --options runtime --entitlements Config/Clip.entitlements)
if [ -n "$SIGN_IDENTITY" ]; then
    echo "🔏 Signing with ${SIGN_IDENTITY}..."
    "${SIGN[@]}" --timestamp --sign "$SIGN_IDENTITY" "$APP_BUNDLE"
elif [ "$RESIGN" = 1 ]; then
    # A requirement that names only the bundle ID lets the Accessibility grant
    # survive rebuilds on this Mac. Fine for development; not for distribution.
    echo "🔏 Signing ad hoc (local use only)..."
    "${SIGN[@]}" --sign - --identifier "$BUNDLE_ID" \
        -r="designated => identifier \"${BUNDLE_ID}\"" "$APP_BUNDLE"
fi
codesign --verify --strict --verbose=1 "$APP_BUNDLE"
echo "✅ Built ${APP_BUNDLE}"

if [ "$INSTALL" = 1 ]; then
    DEST="${HOME}/Applications"
    mkdir -p "$DEST"
    rm -rf "${DEST:?}/Clip.app"
    cp -R "$APP_BUNDLE" "${DEST}/"
    echo "🎉 Installed to ${DEST}/Clip.app"
fi

if [ "$RUN" = 1 ]; then
    open "$APP_BUNDLE"
fi
