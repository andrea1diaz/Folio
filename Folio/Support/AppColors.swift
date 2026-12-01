import SwiftUI
import UIKit

nonisolated extension Color {
    /// How a color changes when Increase Contrast is on. Text moves away from its
    /// background in both appearances. Icons darken in light mode only: in dark mode they
    /// sit between a dark field and a white symbol, so moving either way loses one.
    enum ContrastBoost: Sendable {
        case none, text, icon
    }

    /// A color that switches with the appearance and Increase Contrast. Hex values as `0xRRGGBB`.
    init(light: UInt32, dark: UInt32, boost: ContrastBoost = .none) {
        let normal = (light: UIColor(hex: light), dark: UIColor(hex: dark))
        let high = (
            light: boost == .none ? normal.light : UIColor(hex: Self.mix(light, 0x000000, boost == .text ? 0.35 : 0.25)),
            dark: boost == .text ? UIColor(hex: Self.mix(dark, 0xFFFFFF, 0.4)) : normal.dark
        )
        self.init(
            uiColor: UIColor { @Sendable traits in
                let isHigh = traits.accessibilityContrast == .high
                if traits.userInterfaceStyle == .dark { return isHigh ? high.dark : normal.dark }
                return isHigh ? high.light : normal.light
            })
    }

    private static func mix(_ color: UInt32, _ target: UInt32, _ amount: Double) -> UInt32 {
        func channel(_ shift: UInt32) -> UInt32 {
            let a = Double((color >> shift) & 0xFF)
            let b = Double((target >> shift) & 0xFF)
            return UInt32((a + (b - a) * amount).rounded()) << shift
        }
        return channel(16) | channel(8) | channel(0)
    }
}

nonisolated extension UIColor {
    convenience init(hex: UInt32) {
        self.init(
            red: CGFloat((hex >> 16) & 0xFF) / 255,
            green: CGFloat((hex >> 8) & 0xFF) / 255,
            blue: CGFloat(hex & 0xFF) / 255,
            alpha: 1
        )
    }
}

/// Warm cream surfaces with brown ink and one coral accent. In dark mode surfaces turn into
/// deep browns, ink takes a light cream and the accents stay mid-tone.
extension Color {
    // MARK: - Surfaces
    static let pageCream = Color(light: 0xF3EBDD, dark: 0x1F1A17)
    static let cardCream = Color(light: 0xEFE3D3, dark: 0x2B2420)
    /// Inputs and chips drawn on a card.
    static let fieldCream = Color(light: 0xF8F2E8, dark: 0x3A312B)

    // MARK: - Ink
    static let ink = Color(light: 0x5B4A42, dark: 0xF0E6DA, boost: .text)
    static let inkSoft = Color(light: 0x6E5C51, dark: 0xB8A79A, boost: .text)

    // MARK: - Accents
    /// Primary buttons and the search button. White symbols and labels sit on it.
    static let onAccent = Color(light: 0xFFFFFF, dark: 0xFFFFFF)
    static let accentCoral = Color(light: 0xD1444A, dark: 0xD9494E, boost: .icon)
    /// The bookmark ribbon on a cover, decorative.
    static let bookmarkGold = Color(light: 0xF2B04C, dark: 0xF2B04C)

    /// The two ends of the stats hero card, the one gradient in the app. Text on it is `ink`.
    static let heroStart = Color(light: 0xF6D5C4, dark: 0x4A3029)
    static let heroEnd = Color(light: 0xF3DFA6, dark: 0x4A3E22)

    // MARK: - Highlight colors, the same in light and dark because they tint the page itself
    static let highlightViolet = Color(light: 0x9C79D6, dark: 0x9C79D6)
    static let highlightBlue = Color(light: 0x5F8CDB, dark: 0x5F8CDB)
    static let highlightGreen = Color(light: 0x928E4E, dark: 0x928E4E)
    static let highlightPink = Color(light: 0xDC8CC1, dark: 0xDC8CC1)
    /// A mark on a highlight color, dark in both appearances because the colors are light in both.
    static let onHighlight = Color(light: 0x2B211C, dark: 0x2B211C)

    // MARK: - Reading status accents (icons), the text beside them is `ink`
    static let statusReading = Color(light: 0x7A66B8, dark: 0xA896E0, boost: .icon)
    static let statusFinished = Color(light: 0x4F8A5E, dark: 0x7CBF8C, boost: .icon)
    static let statusUnread = Color(light: 0x5F7F9E, dark: 0x8FB0CF, boost: .icon)

    // MARK: - Studio, the sage, cream and brown look of the book details and library screens
    /// The band behind the cover and the main button. Text on it is `studioInk`.
    static let studioSage = Color(light: 0xC9D3AE, dark: 0x3E4A33)
    /// The sheet that rises under the cover.
    static let studioCream = Color(light: 0xFBF6EA, dark: 0x1E1915)
    /// Outlined cards on the sheet.
    static let studioPaper = Color(light: 0xF1EBDA, dark: 0x2A231E)
    /// Text and the thin outlines around buttons, cards and chips.
    static let studioInk = Color(light: 0x4A2E22, dark: 0xF1E6D6, boost: .text)
    static let studioInkSoft = Color(light: 0x6B4A3A, dark: 0xC4B2A2, boost: .text)
    /// The author line.
    static let studioRed = Color(light: 0xA33A3A, dark: 0xE9918A, boost: .text)
    /// Rating stars, an icon color.
    static let studioGold = Color(light: 0x9C6A1E, dark: 0xE0B060, boost: .icon)
    /// The marker behind a section label. Text on it is `studioInk`.
    static let studioLilac = Color(light: 0xE4D3EC, dark: 0x4A3A57)
    /// Tag tiles in the library's category row. Text and icons on it are `studioInk`.
    static let studioSky = Color(light: 0xCFE0EE, dark: 0x33475A)

    /// The face of a book without a cover image: the color picked at import mostly faded into the studio cream of each
    /// appearance, so `studioInk` reads on it.
    static func studioCoverFace(_ accent: Color) -> Color {
        let accent = UIColor(accent)
        let cream = UIColor(Color.studioCream)
        return Color(
            uiColor: UIColor { @Sendable traits in
                var from = (red: CGFloat(0), green: CGFloat(0), blue: CGFloat(0), alpha: CGFloat(0))
                var to = from
                accent.resolvedColor(with: traits).getRed(&from.red, green: &from.green, blue: &from.blue, alpha: &from.alpha)
                cream.resolvedColor(with: traits).getRed(&to.red, green: &to.green, blue: &to.blue, alpha: &to.alpha)
                func mixed(_ a: CGFloat, _ b: CGFloat) -> CGFloat { a + (b - a) * 0.75 }
                return UIColor(red: mixed(from.red, to.red), green: mixed(from.green, to.green), blue: mixed(from.blue, to.blue), alpha: 1)
            })
    }
}
