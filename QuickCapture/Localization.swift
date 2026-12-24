import Foundation

/// Language chosen in Settings. "system" follows macOS, English being the fallback.
enum AppLanguage: String, CaseIterable, Identifiable {
    case system, french = "fr", english = "en"
    var id: String { rawValue }
    var label: String {
        switch self {
        case .system: return L("System language")
        case .french: return "Français"
        case .english: return "English"
        }
    }
}

enum L10n {
    fileprivate static var bundle = Bundle.main

    static func use(_ language: AppLanguage) {
        let code = language == .system
            ? Bundle.main.preferredLocalizations.first ?? "en"
            : language.rawValue
        bundle = Bundle.main.path(forResource: code, ofType: "lproj").flatMap { Bundle(path: $0) } ?? .main
    }
}

/// Translates an interface string. The English text is the key in Localizable.strings.
func L(_ key: String, _ arguments: CVarArg...) -> String {
    let format = L10n.bundle.localizedString(forKey: key, value: key, table: nil)
    return arguments.isEmpty ? format : String(format: format, arguments: arguments)
}
