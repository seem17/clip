# Shipping Clip to the Mac App Store

Status as of 2026-12-15. The repo, signing and App Store Connect setup are done, and test builds have been uploaded. What is left is testing, the listing and submitting, in the checklist at the end.

## Done in the repo

| Item | Where | Notes |
| --- | --- | --- |
| Xcode project, App Sandbox, hardened runtime | `Clip.xcodeproj`, `Config/` | Bundle ID `com.seem.clip`, team `Z9JVS4QYWT`. `make archive` re-signs with the Apple Distribution certificate and the `Clip Mac App Store` profile |
| Version and build | `Clip.xcodeproj` build settings | `MARKETING_VERSION = 1.0.0`, `CURRENT_PROJECT_VERSION = 3`. Raise the build number for every upload |
| Export compliance | `Info.plist` | `ITSAppUsesNonExemptEncryption = NO` (Clip uses no encryption), so App Store Connect won't ask on each build |
| Category, copyright | `Info.plist` | Productivity; `© 2026 SEEM. MIT License.` |
| Usage strings | `Info.plist` | None needed. Clip uses no camera, microphone, contacts, Apple Events or files dialogs. Accessibility (for auto-paste) has no Info.plist string: macOS shows its own prompt |
| Privacy manifest | `Sources/Clip/Resources/PrivacyInfo.xcprivacy` | No tracking, no collected data. Declares UserDefaults (reason `CA92.1`). File sizes are read with `URLResourceValues`, so no file-timestamp reason is needed |
| App icon | `Sources/Clip/Resources/AppIcon.icon` | Icon Composer icon; Xcode 26 compiles it and generates the flat sizes for macOS 13–15 |
| History migration | `container-migration.plist` | Moves pre-sandbox history into the container on first launch |
| Support page | `docs/index.html` | Live at `https://seem17.github.io/clip/` (GitHub Pages, `main` › `/docs`) |
| Privacy policy | `docs/privacy/index.html` | Live at `https://seem17.github.io/clip/privacy/` |
| Listing copy | `AppStore/listing.md` | Name, subtitle, promo text, keywords, description, review notes, privacy answers, age rating, screenshot plan |

## Done outside the repo

| Item | Notes |
| --- | --- |
| GitHub Pages | On, serving `main` › `/docs`. Both URLs above load |
| App ID | `com.seem.clip`, registered |
| Certificates | Apple Distribution and Mac Installer Distribution, in the login keychain |
| Provisioning profile | `Clip Mac App Store`, installed; `Config/ExportOptions-AppStore.plist` looks for that name |
| App Store Connect app | Created for bundle ID `com.seem.clip` |
| API key | For `make upload`, in `~/.appstoreconnect/private_keys` |

### Builds uploaded

| Build | Result |
| --- | --- |
| 1.0.0 (1) | Rejected (error 91109): the embedded profile kept its download quarantine flag. Xcode's export now strips it |
| 1.0.0 (2) | Accepted, in TestFlight. Built by the old Swift package script, before the Xcode project and without the privacy manifest |
| 1.0.0 (3) | Next: `make upload` from `main` once this PR is merged |

## Left for you

### Upload build 3

- [ ] Merge this PR, so the build carries the privacy manifest and the updated privacy page goes live.
- [ ] `git pull`, then `ASC_KEY_ID=… ASC_ISSUER_ID=… make upload`. It archives, exports `build/export/Clip.pkg` and uploads it. Validation will flag any icon or signing problem here.

### Test the sandboxed build (TestFlight)

- [ ] ⇧⌘V opens the list from any app.
- [ ] Auto-paste after granting Accessibility (System Settings → Privacy & Security → Accessibility). A grant given to an older `com.clip.app` build does not carry over.
- [ ] Copy a file in Finder: it should not show as "deleted", and the 100 MB limit should still skip big folders. The sandbox may block checking files outside the container; if it does, drop the missing-file and folder-size checks.
- [ ] Launch at Login turns on and off.
- [ ] On macOS 26, watch for a system prompt about Clip reading the clipboard. Apple [announced](https://www.macrumors.com/2025/05/12/apple-mac-apps-clipboard-change/) alerts for apps that read the pasteboard without user action; if one appears, allow it and mention it on the support page.
- [ ] Take 1 to 3 screenshots at 1440×900 or 2880×1800 (plan in `AppStore/listing.md`).

### In App Store Connect

- [ ] Check the app name, and that it's free; the listing file suggests `Clip – Clipboard History`.
- [ ] Paste in the listing copy, URLs, keywords and screenshots from `AppStore/listing.md`.
- [ ] App Privacy: *Data Not Collected*.
- [ ] Age rating questionnaire: all *None* → 4+.
- [ ] Pricing and availability: free.
- [ ] Pick build 3, add the review notes from the listing file, and **Submit for Review**.
