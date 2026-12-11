# Shipping Clip to the Mac App Store

The code side is prepared: Clip runs in the App Sandbox, uses `SMAppService` for launch at login, declares a privacy manifest, and `make appstore` produces a signed `.pkg`. The steps below need your Apple Developer account and a Mac.

## 1. One-time setup (developer.apple.com)

1. Join the Apple Developer Program ($99/year).
2. **Identifiers → +**: register an App ID such as `com.yourname.clip`. `com.clip.app` in `Info.plist` is only a local default; the build script swaps in `BUNDLE_ID`.
3. **Certificates → +**: create an **Apple Distribution** certificate and a **Mac Installer Distribution** certificate (it shows as "3rd Party Mac Developer Installer"). Install both in your Keychain.
4. **Profiles → +**: create a **Mac App Store Connect** provisioning profile for that App ID and download it.

## 2. Build the package

```bash
TEAM_ID=ABCDE12345 \
BUNDLE_ID=com.yourname.clip \
PROFILE=~/Downloads/Clip_AppStore.provisionprofile \
BUILD_NUMBER=1 \
make appstore
```

The script builds a universal (Apple silicon + Intel) binary, embeds the profile and privacy manifest, signs it with the sandbox entitlements, and writes `build/appstore/Clip-<version>-<build>.pkg`. Raise `BUILD_NUMBER` for every upload.

Before you upload, test the signed app from `build/appstore/Clip.app`, because the sandbox changes behaviour (see section 5).

## 3. App Store Connect

1. **Apps → + → New macOS App**: choose the bundle ID, set the name (check that "Clip" is still free; if not, try "Clip – Clipboard History" or similar) and the primary language.
2. Upload the `.pkg` with the **Transporter** app (free on the Mac App Store).
3. Fill in the listing:
   - **Category**: Productivity
   - **Screenshots**: at least one at 1280×800, 1440×900, 2560×1600 or 2880×1800
   - **Description, keywords, support URL**
   - **Privacy policy URL**: required. Say that clipboard history stays on the device and nothing is collected or sent.
   - **App Privacy**: "Data Not Collected"
   - **Age rating**, **pricing**, **availability**
4. Add the review notes below, then submit.

### Suggested review notes

> Clip is a menu bar clipboard manager. Press Shift+Command+V in any app to open the history list, then click an item or press Return to paste it.
>
> Accessibility permission is optional. It only lets Clip send a single Command+V keystroke after you pick an item (the "Auto-paste" setting). Without it, Clip copies the item to the clipboard and you paste it yourself. Clipboard history is stored only in the app's sandbox container and never leaves the Mac.

## 4. What changed in the code for the App Store

| Area | Change |
| --- | --- |
| Sandbox | New `Resources/Clip.entitlements` with `com.apple.security.app-sandbox` |
| Launch at login | Only `SMAppService.mainApp`; removed the fallback that wrote `~/Library/LaunchAgents`, which the sandbox blocks and review rejects |
| Storage | Removed the `~/.clip` fallback; history lives in the app's container |
| Auto-paste permission | Uses `CGPreflightPostEventAccess` / `CGRequestPostEventAccess`, the event-posting permission available to sandboxed apps |
| Info.plist | Added category, copyright and `ITSAppUsesNonExemptEncryption = NO`; removed an unused Apple Events usage string |
| Privacy manifest | `PrivacyInfo.xcprivacy` declares the UserDefaults reason (CA92.1) and no data collection |
| File sizes | Reads file sizes with `URLResourceValues` instead of `attributesOfItem` |

## 5. Test these in the sandboxed build

- **Auto-paste**: grant the permission in System Settings → Privacy & Security → Accessibility, then check that ⇧⌘V → Return pastes into another app.
- **Copied files from Finder**: the sandbox may block Clip from checking files outside its container. Check that copied files don't show as "deleted", and that the 100 MB limit still applies to folders. If either breaks, the fix is to stop size-checking folders and stop showing missing-file state in the App Store build.
- **Existing history**: users of the non-sandboxed build keep their old history in `~/Library/Application Support/Clip`. The App Store version starts with an empty history.
- **App icon**: `AppIcon.icns` has no 16×16 or 128×128 images. If App Store validation complains, regenerate it with all sizes, or move to an asset catalog.
