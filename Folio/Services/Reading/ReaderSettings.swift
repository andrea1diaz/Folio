import Foundation

/// How the reader looks, kept for every book.
struct ReaderSettings: Equatable {
    static let fontSizeKey = "reader.fontSize"
    static let themeKey = "reader.theme"
    static let layoutKey = "reader.layout"
    static let fontSizes = SteppedRange(bounds: 0.8...2.0, step: 0.1)
    static let fontSizeStep = fontSizes.step
    static let defaultFontSize = 1.0
    static let defaultTheme = ReaderTheme.sepia
    static let defaultLayout = PageLayout.auto

    var fontSize = defaultFontSize
    var theme = defaultTheme
    var layout = defaultLayout

    static func clamped(_ fontSize: Double) -> Double {
        fontSizes.clamped(fontSize)
    }

    static func canStep(_ fontSize: Double, by delta: Double) -> Bool {
        fontSizes.canStep(fontSize, by: delta)
    }
}
