import AppKit
import Foundation
import Combine
import Carbon.HIToolbox

enum CaptureMode: UInt32, CaseIterable {
    case fullScreen = 1, region = 2, window = 3

    var title: String {
        switch self {
        case .fullScreen: return L("Capture Screen")
        case .region: return L("Capture Area")
        case .window: return L("Capture Window")
        }
    }

    var arguments: [String] {
        switch self {
        case .fullScreen: return NSScreen.captureArgumentsUnderPointer
        case .region: return ["-i"]
        case .window: return ["-i", "-w"]
        }
    }
}

enum ImageFormat: String, CaseIterable, Identifiable {
    case jpeg = "JPEG", png = "PNG"
    var id: String { rawValue }
    var fileExtension: String { self == .jpeg ? "jpg" : "png" }
}

enum ModifierChoice: String, CaseIterable, Identifiable, Codable {
    case commandShift, commandOptionShift, controlOptionCommand, controlCommandShift
    var id: String { rawValue }
    var label: String {
        switch self {
        case .commandShift: return "⌘⇧"
        case .commandOptionShift: return "⌥⌘⇧"
        case .controlOptionCommand: return "⌃⌥⌘"
        case .controlCommandShift: return "⌃⌘⇧"
        }
    }
    var mask: UInt32 {
        switch self {
        case .commandShift: return UInt32(cmdKey | shiftKey)
        case .commandOptionShift: return UInt32(cmdKey | optionKey | shiftKey)
        case .controlOptionCommand: return UInt32(controlKey | optionKey | cmdKey)
        case .controlCommandShift: return UInt32(controlKey | cmdKey | shiftKey)
        }
    }
}

// Physical number-row keys (independent of the current keyboard layout).
enum KeyChoice: String, CaseIterable, Identifiable, Codable {
    case zero = "0", one = "1", two = "2", three = "3", four = "4"
    case five = "5", six = "6", seven = "7", eight = "8", nine = "9"
    case f1 = "F1", f2 = "F2", f3 = "F3", f4 = "F4", f5 = "F5", f6 = "F6"
    case f7 = "F7", f8 = "F8", f9 = "F9", f10 = "F10", f11 = "F11", f12 = "F12"
    var id: String { rawValue }
    var code: UInt32 {
        switch self {
        case .zero: return UInt32(kVK_ANSI_0)
        case .one: return UInt32(kVK_ANSI_1)
        case .two: return UInt32(kVK_ANSI_2)
        case .three: return UInt32(kVK_ANSI_3)
        case .four: return UInt32(kVK_ANSI_4)
        case .five: return UInt32(kVK_ANSI_5)
        case .six: return UInt32(kVK_ANSI_6)
        case .seven: return UInt32(kVK_ANSI_7)
        case .eight: return UInt32(kVK_ANSI_8)
        case .nine: return UInt32(kVK_ANSI_9)
        case .f1: return UInt32(kVK_F1)
        case .f2: return UInt32(kVK_F2)
        case .f3: return UInt32(kVK_F3)
        case .f4: return UInt32(kVK_F4)
        case .f5: return UInt32(kVK_F5)
        case .f6: return UInt32(kVK_F6)
        case .f7: return UInt32(kVK_F7)
        case .f8: return UInt32(kVK_F8)
        case .f9: return UInt32(kVK_F9)
        case .f10: return UInt32(kVK_F10)
        case .f11: return UInt32(kVK_F11)
        case .f12: return UInt32(kVK_F12)
        }
    }
}

struct Hotkey: Codable, Equatable {
    var enabled = true
    var modifiers: ModifierChoice
    var key: KeyChoice
    var label: String { enabled ? modifiers.label + key.rawValue : "Off" }
}

struct CaptureOptions {
    let copy: Bool
    let save: Bool
    let folder: URL
    let format: ImageFormat
    let jpegQuality: Double
    let notifications: Bool
}

final class Settings: ObservableObject {
    private let defaults: UserDefaults
    var onHotkeysChanged: (() -> Void)?
    var onLanguageChanged: (() -> Void)?

    @Published var language: AppLanguage {
        didSet {
            defaults.set(language.rawValue, forKey: "language")
            L10n.use(language)
            status = L("Ready")
            // Rebuild the messages already displayed in the previous language.
            onHotkeysChanged?()
            onLanguageChanged?()
        }
    }

    @Published var copyToClipboard: Bool { didSet { defaults.set(copyToClipboard, forKey: "copy") } }
    @Published var saveToDisk: Bool { didSet { defaults.set(saveToDisk, forKey: "save") } }
    @Published var folderPath: String { didSet { defaults.set(folderPath, forKey: "folder") } }
    @Published var format: ImageFormat { didSet { defaults.set(format.rawValue, forKey: "format") } }
    @Published var jpegQuality: Double { didSet { defaults.set(jpegQuality, forKey: "jpegQuality") } }
    @Published var showThumbnail: Bool { didSet { defaults.set(showThumbnail, forKey: "thumbnail") } }
    @Published var notify: Bool { didSet { defaults.set(notify, forKey: "notify") } }
    @Published var fullHotkey: Hotkey { didSet { saveHotkey(fullHotkey, "fullHotkey") } }
    @Published var areaHotkey: Hotkey { didSet { saveHotkey(areaHotkey, "areaHotkey") } }
    @Published var windowHotkey: Hotkey { didSet { saveHotkey(windowHotkey, "windowHotkey") } }

    @Published var hotkeyErrors: [CaptureMode: String] = [:]
    @Published var status = ""
    @Published var showShortcutGuide = false
    @Published private(set) var shortcutSetupCompleted = false
    /// Apple shortcuts still enabled; nil when macOS cannot tell us.
    @Published private(set) var nativeConflicts: Set<CaptureMode>?

    var canFinishShortcutSetup: Bool { nativeConflicts?.isEmpty ?? true }

    func refreshNativeShortcuts() { nativeConflicts = NativeShortcuts.conflicts() }

    /// Setup completes as soon as both Apple file-only shortcuts are disabled.
    /// Until then we do not register or capture anything.
    func finishShortcutSetup() {
        refreshNativeShortcuts()
        guard canFinishShortcutSetup else { return }
        defaults.set(true, forKey: "requiredShortcutSetupCompleted")
        shortcutSetupCompleted = true
        showShortcutGuide = false
        onHotkeysChanged?()
    }

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        let home = FileManager.default.homeDirectoryForCurrentUser
        let existing = home.appendingPathComponent("Screenshot", isDirectory: true)
        var isDirectory: ObjCBool = false
        let hasExisting = FileManager.default.fileExists(atPath: existing.path, isDirectory: &isDirectory)
            && isDirectory.boolValue
        let fallback = hasExisting ? existing : home.appendingPathComponent("Pictures/QuickCapture", isDirectory: true)
        defaults.register(defaults: [
            "copy": true, "save": true, "folder": fallback.path,
            "format": "JPEG", "jpegQuality": 1.0, "thumbnail": true, "notify": false
        ])
        let savedLanguage = AppLanguage(rawValue: defaults.string(forKey: "language") ?? "") ?? .system
        L10n.use(savedLanguage)
        language = savedLanguage
        copyToClipboard = defaults.bool(forKey: "copy")
        saveToDisk = defaults.bool(forKey: "save")
        folderPath = defaults.string(forKey: "folder") ?? fallback.path
        format = ImageFormat(rawValue: defaults.string(forKey: "format") ?? "") ?? .jpeg
        jpegQuality = min(1, max(0.1, defaults.double(forKey: "jpegQuality")))
        showThumbnail = defaults.bool(forKey: "thumbnail")
        notify = defaults.bool(forKey: "notify")
        func load(_ key: String, fallback: Hotkey) -> Hotkey {
            guard let data = defaults.data(forKey: key),
                  let value = try? JSONDecoder().decode(Hotkey.self, from: data) else { return fallback }
            return value
        }
        fullHotkey = load("fullHotkey", fallback: Hotkey(modifiers: .commandShift, key: .three))
        areaHotkey = load("areaHotkey", fallback: Hotkey(modifiers: .commandShift, key: .four))
        windowHotkey = load("windowHotkey", fallback: Hotkey(enabled: false, modifiers: .commandOptionShift, key: .four))
        shortcutSetupCompleted = defaults.bool(forKey: "requiredShortcutSetupCompleted")
        status = L("Ready")
    }

    private func saveHotkey(_ value: Hotkey, _ key: String) {
        if let data = try? JSONEncoder().encode(value) { defaults.set(data, forKey: key) }
        onHotkeysChanged?()
    }

    func hotkey(for mode: CaptureMode) -> Hotkey {
        switch mode {
        case .fullScreen: return fullHotkey
        case .region: return areaHotkey
        case .window: return windowHotkey
        }
    }

    var options: CaptureOptions {
        CaptureOptions(copy: copyToClipboard, save: saveToDisk,
                       folder: URL(fileURLWithPath: (folderPath as NSString).expandingTildeInPath, isDirectory: true),
                       format: format, jpegQuality: jpegQuality, notifications: notify)
    }
}
