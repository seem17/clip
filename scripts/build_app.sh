#!/usr/bin/env bash
# Builds build/Clip.app: a universal (Apple silicon + Intel) release bundle.
#
#   ./scripts/build_app.sh [--install] [--run]
#
# Signing: set SIGN_IDENTITY to a "Developer ID Application: …" certificate for a
# build you can distribute (hardened runtime + secure timestamp, as notarization
# requires). Without it the app is signed ad hoc, which only suits your own Mac.
set -euo pipefail

DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$DIR"

APP_NAME="Clip"
PLIST_SRC="Sources/Clip/Resources/Info.plist"
BUNDLE_ID="$(/usr/libexec/PlistBuddy -c 'Print :CFBundleIdentifier' "$PLIST_SRC")"
VERSION="$(/usr/libexec/PlistBuddy -c 'Print :CFBundleShortVersionString' "$PLIST_SRC")"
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

echo "🔨 Building ${APP_NAME} ${VERSION} (arm64 + x86_64)..."

# Module caches stay inside .build so nothing is written outside the repository
export CLANG_MODULE_CACHE_PATH="${DIR}/.build/module-cache/clang"
export SWIFT_MODULE_CACHE_PATH="${DIR}/.build/module-cache/swift"
mkdir -p "$CLANG_MODULE_CACHE_PATH" "$SWIFT_MODULE_CACHE_PATH"

SWIFT_FLAGS=(-c release --arch arm64 --arch x86_64 --disable-sandbox)
swift build "${SWIFT_FLAGS[@]}"
BIN_DIR="$(swift build "${SWIFT_FLAGS[@]}" --show-bin-path)"

APP_BUNDLE="${DIR}/build/${APP_NAME}.app"
CONTENTS="${APP_BUNDLE}/Contents"
MACOS="${CONTENTS}/MacOS"
RESOURCES="${CONTENTS}/Resources"

echo "📦 Assembling ${APP_NAME}.app bundle..."
rm -rf "$APP_BUNDLE"
mkdir -p "$MACOS" "$RESOURCES"

cp "${BIN_DIR}/${APP_NAME}" "${MACOS}/${APP_NAME}"
cp "$PLIST_SRC" "${CONTENTS}/Info.plist"
printf 'APPL????' > "${CONTENTS}/PkgInfo"

# Icon: AppIcon.icns covers macOS 13–15. macOS 26+ reads the Liquid Glass icon
# (light, dark, clear and tinted) that actool compiles into Assets.car.
cp Sources/Clip/Resources/AppIcon.icns "${RESOURCES}/AppIcon.icns"
if xcrun --find actool >/dev/null 2>&1; then
    ICON_WORK="$(mktemp -d)"
    if xcrun actool Sources/Clip/Resources/AppIcon.icon \
        --compile "$ICON_WORK" \
        --output-format human-readable-text --errors \
        --output-partial-info-plist "${ICON_WORK}/partial.plist" \
        --app-icon AppIcon --include-all-app-icons \
        --enable-on-demand-resources NO --development-region en \
        --target-device mac --platform macosx \
        --minimum-deployment-target "$(/usr/libexec/PlistBuddy -c 'Print :LSMinimumSystemVersion' "$PLIST_SRC")" \
        >/dev/null && [ -f "${ICON_WORK}/Assets.car" ]; then
        cp "${ICON_WORK}/Assets.car" "${RESOURCES}/Assets.car"
    else
        echo "⚠️  actool could not compile AppIcon.icon; macOS 26+ will show the flat icon." >&2
    fi
    rm -rf "$ICON_WORK"
else
    echo "⚠️  actool not found (needs Xcode 26+); macOS 26+ will show the flat icon." >&2
fi

if [ -n "$SIGN_IDENTITY" ]; then
    echo "🔏 Signing with ${SIGN_IDENTITY} (hardened runtime)..."
    codesign --force --options runtime --timestamp --sign "$SIGN_IDENTITY" "$APP_BUNDLE"
else
    # Ad hoc, with a requirement that names only the bundle ID, so the Accessibility
    # grant survives rebuilds on this Mac. Fine for development; not for distribution.
    echo "🔏 Signing ad hoc (local use only; set SIGN_IDENTITY to distribute)..."
    codesign --force --sign - --identifier "$BUNDLE_ID" \
        -r="designated => identifier \"${BUNDLE_ID}\"" "$APP_BUNDLE"
fi
codesign --verify --strict --verbose=1 "$APP_BUNDLE"

echo "✅ Built ${APP_BUNDLE}"

if [ "$INSTALL" = 1 ]; then
    DEST="${HOME}/Applications"
    mkdir -p "$DEST"
    echo "📲 Installing to ${DEST}/${APP_NAME}.app..."
    rm -rf "${DEST:?}/${APP_NAME}.app"
    cp -R "$APP_BUNDLE" "${DEST}/"
    echo "🎉 Installed to ${DEST}/${APP_NAME}.app"
fi

if [ "$RUN" = 1 ]; then
    echo "🚀 Launching ${APP_NAME}.app..."
    open "$APP_BUNDLE"
fi
