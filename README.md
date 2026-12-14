# Clip 📎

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

Clip is an Xcode project (`Clip.xcodeproj`, Xcode 16+), bundle ID `com.seem.clip`, App Sandbox on.

### 1. Set your signing team (once)
Open `Clip.xcodeproj` → **Clip** target → **Signing & Capabilities** → pick your team,
or put your Team ID in `Config/Signing.xcconfig` (`DEVELOPMENT_TEAM = ABCDE12345`).

### 2. Build and Run
Press **⌘R** in Xcode, or:
```bash
make run        # xcodebuild Release → build/Clip.app, then open it
make install    # copy to ~/Applications
```

### 3. Mac App Store build
```bash
make archive    # signed App Store .pkg in build/export (does not upload)
```
Upload from Xcode Organizer (**Distribute App → App Store Connect**) or Transporter.
See [APPSTORE.md](APPSTORE.md) for the submission checklist and [AppStore/listing.md](AppStore/listing.md) for the listing copy.

> **Auto-paste** needs Accessibility: System Settings → Privacy & Security → Accessibility → enable **Clip**.
> A grant given to an older build (`com.clip.app`, ad-hoc signed) does not carry over.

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
│   └── generate_icon.swift     # Liquid glass AppIcon generator
└── Sources/Clip/
    ├── main.swift              # App entry point
    ├── App/
    │   └── AppDelegate.swift   # Status bar item & window controller
    ├── Models/
    │   ├── ClipItem.swift      # Model for text, images, code, colors
    │   └── ClipboardManager.swift # Clipboard monitor & persistence
    ├── Resources/
    │   ├── Info.plist
    │   ├── Assets.xcassets     # AppIcon
    │   ├── PrivacyInfo.xcprivacy # Privacy manifest (no data collected)
    │   └── container-migration.plist # Moves pre-sandbox history into the container
    ├── Services/
    │   ├── HotkeyManager.swift # Carbon RegisterEventHotKey for ⇧⌘V
    │   ├── LaunchAtLoginManager.swift # SMAppService login item
    │   └── PasteHelper.swift   # CGEvent direct paste into target app
    └── UI/
        ├── FloatingPanel.swift # Frameless liquid glass NSPanel
        ├── ClipboardListView.swift # Pure, minimal list of clipboard items
        └── LiquidGlassModifiers.swift # Frosted glass shaders and borders
```

---

## 📄 License
MIT License.
