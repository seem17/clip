import Foundation
import ServiceManagement

/// Launch-at-login via `SMAppService.mainApp`, the only mechanism allowed for
/// sandboxed Mac App Store apps (writing a LaunchAgent plist is not).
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
            } else {
                if SMAppService.mainApp.status == .enabled {
                    try SMAppService.mainApp.unregister()
                }
            }
        } catch {
            print("SMAppService toggle failed: \(error)")
        }
        refresh()
    }

    public func refresh() {
        isEnabled = (SMAppService.mainApp.status == .enabled)
    }
}
