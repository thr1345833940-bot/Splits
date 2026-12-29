import Foundation

/// Supported UI languages. `.system` follows macOS's preferred language list.
enum AppLanguage: String, CaseIterable, Identifiable, Sendable {
    case system = "system"
    case zhHans = "zh-Hans"
    case zhHant = "zh-Hant"
    case ja = "ja"
    case en = "en"
    case pt = "pt"

    var id: String { rawValue }

    /// Native display name of each option (shown in the language picker).
    var pickerLabel: String {
        switch self {
        case .system: return Voice.languageSystem
        case .zhHans: return "简体中文"
        case .zhHant: return "繁體中文"
        case .ja: return "日本語"
        case .en: return "English"
        case .pt: return "Português"
        }
    }

    /// Resolves `.system` against `preferredLanguages` (testable with custom inputs).
    static func resolve(_ preference: AppLanguage, preferredLanguages: [String] = Locale.preferredLanguages) -> AppLanguage {
        if preference != .system { return preference }
        for raw in preferredLanguages {
            let tag = raw.lowercased()
            if tag.hasPrefix("zh-hant") || tag.hasPrefix("zh-tw") || tag.hasPrefix("zh-hk") || tag.hasPrefix("zh-mo") {
                return .zhHant
            }
            if tag.hasPrefix("zh") { return .zhHans }
            if tag.hasPrefix("ja") { return .ja }
            if tag.hasPrefix("pt") { return .pt }
            if tag.hasPrefix("en") { return .en }
        }
        return .en
    }
}

/// Thread-safe localization state shared across the app (Swift 6 strict-concurrency safe).
enum Localization {
    private static let defaultsKey = "appLanguage"
    private static let state = State()

    private final class State: @unchecked Sendable {
        private let lock = NSLock()
        private var preference: AppLanguage
        private var resolved: AppLanguage

        init() {
            let raw = UserDefaults.standard.string(forKey: Localization.defaultsKey)
            let pref = raw.flatMap(AppLanguage.init(rawValue:)) ?? .system
            preference = pref
            resolved = AppLanguage.resolve(pref)
        }

        func getPreference() -> AppLanguage {
            lock.lock(); defer { lock.unlock() }
            return preference
        }

        func getResolved() -> AppLanguage {
            lock.lock(); defer { lock.unlock() }
            return resolved
        }

        func setPreference(_ newPref: AppLanguage) {
            let res = AppLanguage.resolve(newPref)
            lock.lock()
            preference = newPref
            resolved = res
            lock.unlock()
            UserDefaults.standard.set(newPref.rawValue, forKey: Localization.defaultsKey)
            DispatchQueue.main.async {
                NotificationCenter.default.post(name: .splitsLanguageDidChange, object: newPref.rawValue)
            }
        }
    }

    static var preference: AppLanguage {
        get { state.getPreference() }
        set { state.setPreference(newValue) }
    }

    static var active: AppLanguage { state.getResolved() }
}

extension Notification.Name {
    static let splitsLanguageDidChange = Notification.Name("splitsLanguageDidChange")
}

/// Multi-language lookup used by `Voice`. Keeps English, Portuguese, Simplified Chinese,
/// Traditional Chinese and Japanese in sync.
func L(_ en: String, _ pt: String, _ zhHans: String, _ zhHant: String, _ ja: String) -> String {
    switch Localization.active {
    case .zhHans: return zhHans
    case .zhHant: return zhHant
    case .ja: return ja
    case .pt: return pt
    case .en, .system: return en
    }
}
