import SwiftUI

/// The reader settings as they are stored, so the reader and its settings sheet read the same keys and defaults.
struct StoredReaderSettings: DynamicProperty {
    @AppStorage(ReaderSettings.fontSizeKey) private var storedFontSize = ReaderSettings.defaultFontSize
    @AppStorage(ReaderSettings.themeKey) private var storedTheme = ReaderSettings.defaultTheme
    @AppStorage(ReaderSettings.layoutKey) private var storedLayout = ReaderSettings.defaultLayout
    @AppStorage(AutoTurnPace.storageKey) private var storedAutoTurnSeconds = AutoTurnPace.defaultSeconds

    var value: ReaderSettings {
        ReaderSettings(fontSize: storedFontSize, theme: storedTheme, layout: storedLayout)
    }

    var fontSize: Binding<Double> { $storedFontSize }
    var theme: Binding<ReaderTheme> { $storedTheme }
    var layout: Binding<PageLayout> { $storedLayout }
    /// Kept apart from `value`, so a new pace never resubmits the navigator's preferences.
    var autoTurnPace: Binding<Int> { $storedAutoTurnSeconds }

    func reset() {
        storedFontSize = ReaderSettings.defaultFontSize
        storedTheme = ReaderSettings.defaultTheme
        storedLayout = ReaderSettings.defaultLayout
        storedAutoTurnSeconds = AutoTurnPace.defaultSeconds
    }
}
