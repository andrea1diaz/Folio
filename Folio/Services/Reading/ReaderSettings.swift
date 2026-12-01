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

    /// Whether one more step by `delta` still changes the size, so the button can be turned off at the limit.
    static func canStep(_ fontSize: Double, by delta: Double) -> Bool {
        clamped(fontSize + delta) != clamped(fontSize)
    }
}
