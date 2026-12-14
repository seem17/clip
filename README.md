<p align="center">
  <img src="docs/icon.png" width="160" alt="Clip app icon: a paperclip on a stack of glass cards">
</p>

# Clip

A sleek, minimalistic macOS clipboard manager built with **Swift**, **SwiftUI**, and **AppKit**. Designed with pure minimalism and Apple's **Liquid Glass** aesthetic.

![macOS 13+](https://img.shields.io/badge/macOS-13.0%2B-blue?style=flat-square)
![Swift 5.9+](https://img.shields.io/badge/Swift-5.9%2B-orange?style=flat-square)
![License](https://img.shields.io/badge/License-MIT-green?style=flat-square)

---

## ✨ Philosophy & Design

When you press **`⇧⌘V` (Shift + Cmd + V)**, Clip opens **only** a clean, distraction-free liquid glass list of your recent clipboard items:
- **Zero Clutter**: No search bars, no category tabs, no clue banners, no side panels, and no complicated menus.
- **Liquid Glass Aesthetic**: Native frosted translucency (`NSVisualEffectView` HUD vibrancy), subtle specular glass border, and soft ambient drop shadows.
- **Configurable History Limit**: Keeps recent copied items (default 30, customizable up to 100 in Settings) with automatic deduplication.
- **Effortless Paste**:
  - Click any item, or navigate with `↑` / `↓` and hit `Return` to paste directly into your active app.
  - Press `Esc` or click outside to dismiss.
- **Dedicated Settings Window (`⌘,`)**:
  - Right-click the menubar icon to open Settings.
  - Adjust history limit (10–100 items), toggle auto-paste, enable sound effects, configure palette width and height presets, set text preview line count, or clear history.
- **Autorun on Boot**: Automatically runs when your Mac turns on via macOS `SMAppService`.
- **Menubar Companion**: Lives unobtrusively in your status bar (`paperclip` icon) with quick access to launch settings, preferences, and quit.

---

## ⌨️ How to Use

| Interaction | Action |
| :--- | :--- |
| **`⇧ ⌘ V`** (`Shift + Cmd + V`) | **Open clipboard list anywhere** |
| **`↑` / `↓`** | Move selection up and down |
| **`Return` / `Enter`** | Paste selected item into active application and close |
| **Click** | Click any item to paste it directly |
| **`⌫` (Delete)** / **`✕`** | Remove selected or hovered item from history |
| **`Esc`** | Dismiss list |

---

## 🚀 Quick Start

Clip is an Xcode project (`Clip.xcodeproj`, Xcode 26+), bundle ID `com.seem.clip`, App Sandbox on.

### 1. Set your signing team (once)
The project is set to the author's team. To build it with yours, create `Config/Signing.local.xcconfig` (untracked) with `DEVELOPMENT_TEAM = ABCDE12345`, or `DEVELOPMENT_TEAM =` to sign ad hoc.

### 2. Build and Run
Press **⌘R** in Xcode, or:
```bash
make run        # xcodebuild Release → build/Clip.app, then open it
make install    # copy to ~/Applications
```

### 3. Mac App Store build
```bash
make archive    # signed App Store .pkg in build/export (does not upload)
ASC_KEY_ID=... ASC_ISSUER_ID=... make upload    # the same, then upload it
```
This needs the **Apple Distribution** and **Mac Installer Distribution** certificates in your keychain, and the `Clip Mac App Store` provisioning profile installed (double-click it). Uploading also needs an App Store Connect API key in `~/.appstoreconnect/private_keys`, or use [Transporter](https://apps.apple.com/app/transporter/id1450874784) instead.
See [APPSTORE.md](APPSTORE.md) for the submission checklist and [AppStore/listing.md](AppStore/listing.md) for the listing copy.

Raise `CURRENT_PROJECT_VERSION` before every upload: App Store Connect rejects a build number it has already seen.

### 4. Grant Accessibility (for auto-paste)
Clip opens its Settings on first launch. Auto-paste sends ⌘V to the app you were using, which macOS only allows once **Clip** is enabled in **System Settings › Privacy & Security › Accessibility**. Without it, picking an item still copies it, and you paste with ⌘V yourself. A grant given to an older build (`com.clip.app`) does not carry over.

Building needs Xcode 26 or later (for the Liquid Glass app icon); the app runs on macOS 13 and later, on both Apple silicon and Intel.

---

## 📦 Releasing outside the App Store

`make dmg` builds a universal `Clip.app` and packs it into `build/Clip-<version>.dmg`. Set the version in Xcode under the **Clip** target (`MARKETING_VERSION`, and bump `CURRENT_PROJECT_VERSION`).

Without a signing team the app is signed ad hoc, which is fine on your own Mac, but on any other Mac Gatekeeper blocks it until the user approves it in System Settings. To ship a DMG that opens normally:

1. Join the [Apple Developer Program](https://developer.apple.com/programs/) and create a **Developer ID Application** certificate (Xcode › Settings › Accounts › Manage Certificates).
2. Save notarization credentials once, using an [app-specific password](https://support.apple.com/102654):
   ```bash
   xcrun notarytool store-credentials clip-notary --apple-id YOUR_APPLE_ID --team-id YOUR_TEAM_ID
   ```
3. Build, sign, notarize and staple:
   ```bash
   SIGN_IDENTITY="Developer ID Application: Your Name (YOUR_TEAM_ID)" NOTARY_PROFILE=clip-notary make dmg
   ```

The app icon lives in `Sources/Clip/Resources/AppIcon.icon`; open it in Icon Composer to edit it, then run `make icon` to re-render `docs/icon.png`. Xcode generates the flat fallback for macOS 13–15 itself.

---

## 🏗️ Architecture

```
Clip/
├── Clip.xcodeproj              # Xcode project (synchronized folder: Sources/Clip)
├── Config/
│   ├── Signing.xcconfig        # Bundle ID, team, sandbox, hardened runtime
│   ├── Clip.entitlements       # App Sandbox
│   └── ExportOptions-AppStore.plist
├── Makefile                    # Build, archive & icon helpers
├── scripts/
│   ├── build_app.sh            # xcodebuild Release → build/Clip.app
│   ├── archive_appstore.sh     # Archive + export App Store .pkg (no upload)
│   ├── create_dmg.sh           # DMG packaging, notarization & stapling
│   └── export_icon.swift       # Renders AppIcon.icon into docs/icon.png
└── Sources/Clip/
    ├── main.swift              # App entry point
    ├── App/
    │   └── AppDelegate.swift   # Status bar item & window controller
    ├── Models/
    │   ├── ClipItem.swift      # Model for text, images, code, colors
    │   └── ClipboardManager.swift # Clipboard monitor & persistence
    ├── Resources/
    │   ├── Info.plist
    │   ├── AppIcon.icon        # Icon Composer source, compiled by Xcode
    │   ├── PrivacyInfo.xcprivacy # Privacy manifest (no data collected)
    │   └── container-migration.plist # Moves pre-sandbox history into the container
    ├── Services/
    │   ├── HotkeyManager.swift # Carbon RegisterEventHotKey for ⇧⌘V
    │   ├── LaunchAtLoginManager.swift # SMAppService login item
    │   └── PasteHelper.swift   # CGEvent direct paste into target app
    └── UI/
        ├── FloatingPanel.swift # Frameless liquid glass NSPanel
        ├── ClipboardListView.swift # Pure, minimal list of clipboard items
        ├── SettingsView.swift  # Settings window content
        └── LiquidGlassModifiers.swift # Frosted glass shaders and borders
```

---

## 📄 License
MIT License. See [LICENSE](LICENSE).
