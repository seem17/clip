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
- **Autorun on Boot**: Automatically runs when your Mac turns on via macOS `SMAppService` and `LaunchAgent`.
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

### 1. Build and Run
From the `Clip` directory:
```bash
make run
```
or:
```bash
./scripts/build_app.sh --run
```

### 2. Install to Applications
To install `Clip.app` into `~/Applications`:
```bash
make install
```

### 3. Grant Accessibility (for auto-paste)
Clip opens its Settings on first launch. Auto-paste sends ⌘V to the app you were using, which macOS only allows once **Clip** is enabled in **System Settings › Privacy & Security › Accessibility**. Without it, picking an item still copies it, and you paste with ⌘V yourself.

### 4. Open in Xcode
```bash
open Package.swift
```

Building needs Xcode 26 or later (for the Liquid Glass app icon); the app runs on macOS 13 and later, on both Apple silicon and Intel.

---

## 📦 Releasing

`make dmg` builds a universal `Clip.app` and packs it into `build/Clip-<version>.dmg`. Set the version in `Sources/Clip/Resources/Info.plist` (`CFBundleShortVersionString`, and bump `CFBundleVersion`).

Unsigned builds are fine on your own Mac, but on any other Mac Gatekeeper blocks them until the user approves them in System Settings. To ship a DMG that opens normally:

1. Join the [Apple Developer Program](https://developer.apple.com/programs/) and create a **Developer ID Application** certificate (Xcode › Settings › Accounts › Manage Certificates).
2. Save notarization credentials once, using an [app-specific password](https://support.apple.com/102654):
   ```bash
   xcrun notarytool store-credentials clip-notary --apple-id YOUR_APPLE_ID --team-id YOUR_TEAM_ID
   ```
3. Build, sign, notarize and staple:
   ```bash
   SIGN_IDENTITY="Developer ID Application: Your Name (YOUR_TEAM_ID)" NOTARY_PROFILE=clip-notary make dmg
   ```

The app icon lives in `Sources/Clip/Resources/AppIcon.icon`; open it in Icon Composer to edit it, then run `make icon` to re-render the fallback `AppIcon.icns` (macOS 13–15) and `docs/icon.png`.

---

## 🏗️ Architecture

```
Clip/
├── Package.swift               # Swift Package manifest (macOS 13+)
├── Makefile                    # Build & run helpers
├── scripts/
│   ├── build_app.sh            # Universal release build, icon compile & signing
│   ├── create_dmg.sh           # DMG packaging, notarization & stapling
│   └── export_icon.swift       # Renders AppIcon.icon into AppIcon.icns + docs/icon.png
└── Sources/Clip/
    ├── main.swift              # App entry point
    ├── App/
    │   └── AppDelegate.swift   # Status bar item & window controller
    ├── Models/
    │   ├── ClipItem.swift      # Model for text, images, code, colors
    │   └── ClipboardManager.swift # 30-item clipboard monitor & persistence
    ├── Services/
    │   ├── HotkeyManager.swift # Carbon RegisterEventHotKey for ⇧⌘V
    │   ├── LaunchAtLoginManager.swift # SMAppService & LaunchAgent autorun
    │   └── PasteHelper.swift   # CGEvent direct paste into target app
    ├── Resources/
    │   ├── AppIcon.icon        # Icon Composer source (Liquid Glass, macOS 26+)
    │   ├── AppIcon.icns        # Rendered fallback icon for macOS 13–15
    │   └── Info.plist
    └── UI/
        ├── FloatingPanel.swift # Frameless liquid glass NSPanel
        ├── ClipboardListView.swift # Pure, minimal list of clipboard items
        ├── SettingsView.swift  # Settings window content
        └── LiquidGlassModifiers.swift # Frosted glass shaders and borders
```

---

## 📄 License
MIT License. See [LICENSE](LICENSE).
