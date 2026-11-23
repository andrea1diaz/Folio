import Foundation

/// How the reader looks, kept for every book.
struct ReaderSettings: Equatable {
    static let fontSizeKey = "reader.fontSize"
    static let themeKey = "reader.theme"
    static let layoutKey = "reader.layout"
    static let fontSizeRange = 0.8...2.0
    static let fontSizeStep = 0.1
    static let defaultFontSize = 1.0
    static let defaultTheme = ReaderTheme.sepia
    static let defaultLayout = PageLayout.auto

    var fontSize = defaultFontSize
    var theme = defaultTheme
    var layout = defaultLayout

    static func clamped(_ fontSize: Double) -> Double {
        let stepped = (fontSize / fontSizeStep).rounded() * fontSizeStep
        return min(max(stepped, fontSizeRange.lowerBound), fontSizeRange.upperBound)
    }
}
