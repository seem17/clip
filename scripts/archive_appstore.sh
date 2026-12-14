#!/usr/bin/env bash
# Archive Clip and export a signed Mac App Store .pkg into build/export.
# This does NOT upload anything. Upload separately (Xcode Organizer >
# Distribute App, or `xcrun altool --upload-app` / Transporter).
set -euo pipefail

DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$DIR"

ARCHIVE="build/Clip.xcarchive"
rm -rf "$ARCHIVE" build/export

xcodebuild -project Clip.xcodeproj -scheme Clip -configuration Release \
    -archivePath "$ARCHIVE" -allowProvisioningUpdates archive

xcodebuild -exportArchive -archivePath "$ARCHIVE" \
    -exportOptionsPlist Config/ExportOptions-AppStore.plist \
    -exportPath build/export -allowProvisioningUpdates

echo "✅ Exported: $(ls build/export/*.pkg)"
