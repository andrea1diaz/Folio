import Foundation

/// A language the person can give a book, by its code and its name in their own language.
struct LanguageChoice: Identifiable, Equatable {
    let code: String
    let name: String

    var id: String { code }

    /// Every two-letter language, sorted by name, with `current` kept when it isn't one of them, such as `en-US`.
    static func all(keeping current: String, locale: Locale = .current) -> [LanguageChoice] {
        var choices = Locale.LanguageCode.isoLanguageCodes
            .map(\.identifier)
            .filter { $0.count == 2 }
            .compactMap { code in locale.localizedString(forLanguageCode: code).map { LanguageChoice(code: code, name: $0) } }
        if !current.isEmpty, !choices.contains(where: { $0.code == current }) {
            choices.append(LanguageChoice(code: current, name: locale.localizedString(forIdentifier: current) ?? current))
        }
        return choices.sorted { $0.name.localizedStandardCompare($1.name) == .orderedAscending }
    }
}
