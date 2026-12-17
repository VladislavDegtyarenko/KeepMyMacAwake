import Foundation

enum AppLanguage: String, CaseIterable {
    case system
    case english = "en"
    case ukrainian = "uk"
    case german = "de"
    case spanish = "es"
    case french = "fr"
    case polish = "pl"
    case brazilianPortuguese = "pt-BR"
    case japanese = "ja"
    case simplifiedChinese = "zh-Hans"

    static let STORAGE_KEY = "appLanguage"

    var locale: Locale {
        self == .system ? .autoupdatingCurrent : Locale(identifier: rawValue)
    }

    var nativeName: String {
        switch self {
        case .system:
            return "\(Self.localized("System Default")) (\(Self.systemLanguageName))"
        case .english: return "English"
        case .ukrainian: return "Українська"
        case .german: return "Deutsch"
        case .spanish: return "Español"
        case .french: return "Français"
        case .polish: return "Polski"
        case .brazilianPortuguese: return "Português (Brasil)"
        case .simplifiedChinese: return "简体中文"
        case .japanese: return "日本語"
        }
    }

    private static var systemLanguageName: String {
        let supported = Bundle.main.preferredLocalizations.first.flatMap(AppLanguage.init(rawValue:)) ?? .english
        let preferred = Locale(identifier: Locale.preferredLanguages.first ?? "en")
        let code = preferred.language.languageCode

        guard let code, code != supported.locale.language.languageCode,
              let name = preferred.localizedString(forLanguageCode: code.identifier) else {
            return supported.nativeName
        }

        return "\(name.capitalized(with: preferred)) → \(supported.nativeName)"
    }

    /** Resolve messages outside SwiftUI using the same preference as the picker. */
    static func localized(_ key: String) -> String {
        let saved = UserDefaults.standard.string(forKey: STORAGE_KEY) ?? ""
        guard let language = AppLanguage(rawValue: saved), language != .system,
              let url = Bundle.main.url(forResource: language.rawValue, withExtension: "lproj"),
              let bundle = Bundle(url: url) else {
            return Bundle.main.localizedString(forKey: key, value: nil, table: nil)
        }

        return bundle.localizedString(forKey: key, value: nil, table: nil)
    }
}
