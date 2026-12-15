import Foundation
import AppKit
import CoreGraphics

public struct PasteHelper {
    private static var didRequestAccessibility = false

    public static func pasteItem(_ item: ClipItem, previouslyActiveApp: NSRunningApplication? = nil) {
        ClipboardManager.shared.copyToPasteboard(item: item)

        if ClipSettings.shared.playSounds {
            NSSound(named: "Tink")?.play()
        }

        // Give focus back to the target application
        if let app = previouslyActiveApp {
            app.activate(options: [.activateIgnoringOtherApps])
        }

        // Simulate Cmd+V only if autoPaste is enabled
        guard ClipSettings.shared.autoPaste else { return }

        // Without Accessibility the synthetic ⌘V is silently dropped. The item is
        // already on the clipboard, so ask for the permission once per session.
        guard isAccessibilityGranted else {
            if !didRequestAccessibility {
                didRequestAccessibility = true
                _ = CGRequestPostEventAccess()
            }
            return
        }

        // Delay to allow frontmost app to regain window server key focus
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
            simulateCmdV()
        }
    }

    public static func simulateCmdV() {
        // Posting synthetic key events needs the user's Accessibility grant (the
        // "post event" TCC service). Without it CGEvent.post is silently dropped.
        guard CGPreflightPostEventAccess() else {
            NSLog("Clip: auto-paste skipped, post-event (Accessibility) access not granted")
            return
        }
        guard let source = CGEventSource(stateID: .combinedSessionState) else { return }

        // Key code 9 is 'v' / 'V'
        let vKeyCode: CGKeyCode = 9

        guard let keyDown = CGEvent(keyboardEventSource: source, virtualKey: vKeyCode, keyDown: true),
              let keyUp = CGEvent(keyboardEventSource: source, virtualKey: vKeyCode, keyDown: false) else {
            return
        }

        keyDown.flags = .maskCommand
        keyUp.flags = .maskCommand

        // Post single keystroke to session event tap
        keyDown.post(tap: .cgSessionEventTap)
        keyUp.post(tap: .cgSessionEventTap)
    }

    /// Clip only posts a ⌘V keystroke, so it asks for the narrow "post event"
    /// permission (listed under Accessibility in System Settings) and never calls
    /// the AX APIs. App Review rejects apps that use Accessibility APIs for
    /// non-accessibility purposes (Guideline 2.4.5), and those APIs don't work
    /// under App Sandbox anyway. This is also the same check simulateCmdV() uses,
    /// so Settings can't report "granted" while paste is skipped.
    public static var isAccessibilityGranted: Bool {
        return CGPreflightPostEventAccess()
    }

    public static func promptForAccessibility() {
        _ = CGRequestPostEventAccess()

        let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility")!
        NSWorkspace.shared.open(url)
    }
}
