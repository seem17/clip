import Foundation
import ServiceManagement

/// Launch-at-login via `SMAppService.mainApp`, the only mechanism available to a
/// sandboxed Mac App Store app. (The old ~/Library/LaunchAgents fallback can't work
/// under App Sandbox: the home directory resolves to the app's container.)
public final class LaunchAtLoginManager: ObservableObject {
    public static let shared = LaunchAtLoginManager()

    @Published public private(set) var isEnabled: Bool = false

    private init() {
        refresh()
    }

    public func setLaunchAtLogin(enabled: Bool) {
        do {
            if enabled {
                if SMAppService.mainApp.status != .enabled {
                    try SMAppService.mainApp.register()
                }
            } else if SMAppService.mainApp.status == .enabled {
                try SMAppService.mainApp.unregister()
            }
        } catch {
            NSLog("Clip: SMAppService toggle failed: \(error)")
        }
        refresh()
    }

    public func refresh() {
        isEnabled = (SMAppService.mainApp.status == .enabled)
    }
}
