import Foundation
import SwiftUI
import Combine

public final class ClipSettings: ObservableObject {
    public static let shared = ClipSettings()

    private let defaults = UserDefaults.standard

    // Keys
    private let kHistoryLimit = "clip_historyLimit"
    private let kAutoPaste = "clip_autoPaste"
    private let kPlaySounds = "clip_playSounds"
    private let kPreviewLines = "clip_previewLines"
    private let kWindowWidth = "clip_windowWidth"
    private let kWindowHeight = "clip_windowHeight"
    private let kAppearanceMode = "clip_appearanceMode"

    public enum AppearanceMode: String, CaseIterable, Identifiable {
        case system = "System"
        case dark = "Dark"
        case light = "Light"

        public var id: String { rawValue }
    }

    // Palette size presets offered in Settings. The defaults must be among them,
    // otherwise the pickers show an empty selection.
    public static let widthPresets: [(label: String, value: CGFloat)] = [
        ("Compact", 280), ("Standard", 320), ("Wide", 400)
    ]
    public static let heightPresets: [(label: String, value: CGFloat)] = [
        ("Small", 340), ("Medium", 400), ("Large", 500)
    ]
    public static let defaultWindowWidth: CGFloat = 320
    public static let defaultWindowHeight: CGFloat = 400

    /// Snaps a stored size to the closest preset, so values saved by older builds
    /// still match a picker entry.
    private static func nearestPreset(
        to stored: Double,
        in presets: [(label: String, value: CGFloat)],
        fallback: CGFloat
    ) -> CGFloat {
        guard stored > 0 else { return fallback }
        return presets.min { abs($0.value - stored) < abs($1.value - stored) }?.value ?? fallback
    }

    @Published public var appearanceMode: AppearanceMode {
        didSet {
            defaults.set(appearanceMode.rawValue, forKey: kAppearanceMode)
        }
    }

    @Published public var historyLimit: Int {
        didSet {
            defaults.set(historyLimit, forKey: kHistoryLimit)
            ClipboardManager.shared.enforceLimit()
        }
    }

    // Off by default: auto-paste posts a synthetic ⌘V, which needs the user's
    // Accessibility (post-event) grant. Keeping it opt-in lowers the App Review
    // risk under Guideline 2.4.5. Users who already chose a value keep it.
    @Published public var autoPaste: Bool {
        didSet {
            defaults.set(autoPaste, forKey: kAutoPaste)
        }
    }

    @Published public var playSounds: Bool {
        didSet {
            defaults.set(playSounds, forKey: kPlaySounds)
        }
    }

    @Published public var previewLines: Int {
        didSet {
            defaults.set(previewLines, forKey: kPreviewLines)
        }
    }

    @Published public var windowWidth: CGFloat {
        didSet {
            defaults.set(Double(windowWidth), forKey: kWindowWidth)
        }
    }

    @Published public var windowHeight: CGFloat {
        didSet {
            defaults.set(Double(windowHeight), forKey: kWindowHeight)
        }
    }

    private init() {
        if let savedAppearance = defaults.string(forKey: kAppearanceMode),
           let mode = AppearanceMode(rawValue: savedAppearance) {
            self.appearanceMode = mode
        } else {
            self.appearanceMode = .system
        }
        self.historyLimit = defaults.object(forKey: kHistoryLimit) != nil ? defaults.integer(forKey: kHistoryLimit) : 30
        self.autoPaste = defaults.object(forKey: kAutoPaste) != nil ? defaults.bool(forKey: kAutoPaste) : false
        self.playSounds = defaults.object(forKey: kPlaySounds) != nil ? defaults.bool(forKey: kPlaySounds) : false
        self.previewLines = defaults.object(forKey: kPreviewLines) != nil ? defaults.integer(forKey: kPreviewLines) : 2
        self.windowWidth = Self.nearestPreset(
            to: defaults.double(forKey: kWindowWidth),
            in: Self.widthPresets,
            fallback: Self.defaultWindowWidth
        )
        self.windowHeight = Self.nearestPreset(
            to: defaults.double(forKey: kWindowHeight),
            in: Self.heightPresets,
            fallback: Self.defaultWindowHeight
        )
    }

    public func resetToDefaults() {
        self.appearanceMode = .system
        self.historyLimit = 30
        self.autoPaste = false
        self.playSounds = false
        self.previewLines = 2
        self.windowWidth = Self.defaultWindowWidth
        self.windowHeight = Self.defaultWindowHeight
    }
}
