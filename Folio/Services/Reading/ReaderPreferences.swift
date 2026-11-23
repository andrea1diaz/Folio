import ReadiumNavigator

/// Turns the reader settings into what Readium's navigator understands.
enum ReaderPreferences {
    static func make(from settings: ReaderSettings) -> EPUBPreferences {
        let isSingle = settings.layout == .single
        return EPUBPreferences(
            columnCount: isSingle ? .one : .auto,
            fontSize: ReaderSettings.clamped(settings.fontSize),
            spread: isSingle ? .never : .auto,
            theme: theme(for: settings.theme))
    }

    private static func theme(for theme: ReaderTheme) -> Theme {
        switch theme {
        case .paper: .light
        case .sepia: .sepia
        case .night: .dark
        }
    }
}
