# Shipping Clip to the Mac App Store

Status as of 2026-12-14. Everything that can be done in the repo without a Mac is done. What is left needs Xcode, your signing team or App Store Connect, and is listed as a checklist at the end.

## Done in the repo

| Item | Where | Notes |
| --- | --- | --- |
| Xcode project, App Sandbox, hardened runtime | `Clip.xcodeproj`, `Config/` | Bundle ID `com.seem.clip`, team `Z9JVS4QYWT`. `make archive` re-signs with the Apple Distribution certificate and the `Clip Mac App Store` profile |
| Version and build | `Clip.xcodeproj` build settings | `MARKETING_VERSION = 1.0.0`, `CURRENT_PROJECT_VERSION = 1`. Raise the build number for every upload |
| Export compliance | `Info.plist` | `ITSAppUsesNonExemptEncryption = NO` (Clip uses no encryption), so App Store Connect won't ask on each build |
| Category, copyright | `Info.plist` | Productivity; `© 2026 SEEM. MIT License.` |
| Usage strings | `Info.plist` | None needed. Clip uses no camera, microphone, contacts, Apple Events or files dialogs. Accessibility (for auto-paste) has no Info.plist string: macOS shows its own prompt |
| Privacy manifest | `Sources/Clip/Resources/PrivacyInfo.xcprivacy` | No tracking, no collected data. Declares UserDefaults (reason `CA92.1`). File sizes are read with `URLResourceValues`, so no file-timestamp reason is needed |
| App icon | `Sources/Clip/Resources/AppIcon.icon` | Icon Composer icon; Xcode 26 compiles it and generates the flat sizes for macOS 13–15 |
| History migration | `container-migration.plist` | Moves pre-sandbox history into the container on first launch |
| Support page | `docs/index.html` | Served at `https://seem17.github.io/clip/` once Pages is on |
| Privacy policy | `docs/privacy/index.html` | Served at `https://seem17.github.io/clip/privacy/` |
| Listing copy | `AppStore/listing.md` | Name, subtitle, promo text, keywords, description, review notes, privacy answers, age rating, screenshot plan |

## Left for you

### On github.com (2 minutes)

- [ ] **Turn on GitHub Pages**: repo Settings → Pages → Source: *Deploy from a branch*, branch `main`, folder `/docs`. Then check that `https://seem17.github.io/clip/` and `/privacy/` load. App Store Connect needs both URLs to work.

### On developer.apple.com

- [ ] Register the App ID `com.seem.clip`, if it isn't yet.
- [ ] Install the **Apple Distribution** and **Mac Installer Distribution** certificates in your keychain.
- [ ] Create and install (double-click) a Mac App Store provisioning profile named exactly `Clip Mac App Store`; `Config/ExportOptions-AppStore.plist` looks for that name.

### In Xcode on a Mac

- [ ] Use Xcode 26 or later (needed for the `.icon` app icon). Build and run once (⌘R).
- [ ] Confirm `PrivacyInfo.xcprivacy` and `container-migration.plist` end up in `Clip.app/Contents/Resources` (they should, through the synchronized `Sources/Clip` folder).
- [ ] Test in the sandboxed build:
  - [ ] ⇧⌘V opens the list from any app.
  - [ ] Auto-paste after granting Accessibility (System Settings → Privacy & Security → Accessibility). A grant given to an older `com.clip.app` build does not carry over.
  - [ ] Copy a file in Finder: it should not show as "deleted", and the 100 MB limit should still skip big folders. The sandbox may block checking files outside the container; if it does, drop the missing-file and folder-size checks.
  - [ ] Launch at Login turns on and off.
  - [ ] On macOS 26, watch for a system prompt about Clip reading the clipboard. Apple [announced](https://www.macrumors.com/2025/05/12/apple-mac-apps-clipboard-change/) alerts for apps that read the pasteboard without user action; if one appears, allow it and mention it on the support page.
- [ ] Take 1 to 3 screenshots at 1440×900 or 2880×1800 (plan in `AppStore/listing.md`).
- [ ] `make archive`, then upload `build/export/Clip.pkg` with Transporter, or run `ASC_KEY_ID=… ASC_ISSUER_ID=… make upload`. Validation will flag any icon or signing problem here.

### In App Store Connect

- [ ] Apps → + → New macOS App: bundle ID `com.seem.clip`, name `Clip – Clipboard History` (check it's free), SKU from the listing file.
- [ ] Paste in the listing copy, URLs, keywords and screenshots from `AppStore/listing.md`.
- [ ] App Privacy: *Data Not Collected*.
- [ ] Age rating questionnaire: all *None* → 4+.
- [ ] Pricing and availability. A paid app also needs the Paid Apps agreement and tax and bank details.
- [ ] Pick the uploaded build, add the review notes from the listing file, and **Submit for Review**.
