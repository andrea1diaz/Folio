import SwiftUI
import Testing
import UIKit

@testable import Folio

@MainActor
struct PaletteContrastTests {
    nonisolated struct Appearance: Sendable, CustomTestStringConvertible {
        let style: UIUserInterfaceStyle
        let contrast: UIAccessibilityContrast
        var testDescription: String { "\(style == .dark ? "dark" : "light")\(contrast == .high ? ", increased contrast" : "")" }
        @MainActor var traits: UITraitCollection {
            UITraitCollection { traits in
                traits.userInterfaceStyle = style
                traits.accessibilityContrast = contrast
            }
        }
    }

    /// Light and dark, each with Increase Contrast off and on.
    nonisolated static let appearances: [Appearance] = [
        Appearance(style: .light, contrast: .normal), Appearance(style: .light, contrast: .high),
        Appearance(style: .dark, contrast: .normal), Appearance(style: .dark, contrast: .high),
    ]

    static let surfaces: [(String, Color)] = [("page", .pageCream), ("card", .cardCream), ("field", .fieldCream)]
    static let statuses: [(String, Color)] = [("reading", .statusReading), ("finished", .statusFinished), ("unread", .statusUnread)]

    @Test(arguments: appearances)
    func inkReadsOnEverySurface(style: Appearance) {
        for (name, surface) in Self.surfaces {
            let ink = contrast(.ink, surface, style)
            let soft = contrast(.inkSoft, surface, style)
            #expect(ink >= 4.5, "ink on \(name): \(ink)")
            #expect(soft >= 4.5, "soft ink on \(name): \(soft)")
        }
    }

    @Test(arguments: appearances)
    func statusIconsReadOnTheCard(style: Appearance) {
        for (name, color) in Self.statuses {
            let ratio = contrast(color, .cardCream, style)
            #expect(ratio >= 3, "\(name) on card: \(ratio)")
        }
    }

    @Test(arguments: appearances)
    func coralReadsAsAnIconAndHoldsWhiteLabels(style: Appearance) {
        let onPage = contrast(.accentCoral, .pageCream, style)
        let white = contrast(.onAccent, .accentCoral, style)
        #expect(onPage >= 3, "coral on page: \(onPage)")
        #expect(white >= 3, "white on coral: \(white)")
    }

    static let highlights: [(String, Color)] = [
        ("violet", .highlightViolet), ("blue", .highlightBlue), ("green", .highlightGreen), ("pink", .highlightPink),
    ]

    @Test(arguments: appearances)
    func theMarkOnAHighlightColorIsReadable(style: Appearance) {
        for (name, color) in Self.highlights {
            let ratio = contrast(.onHighlight, color, style)
            #expect(ratio >= 4.5, "mark on \(name): \(ratio)")
        }
    }

    @Test(arguments: appearances)
    func inkReadsOnBothEndsOfTheHeroGradient(style: Appearance) {
        for (name, color) in [("start", Color.heroStart), ("end", Color.heroEnd)] {
            let ratio = contrast(.ink, color, style)
            #expect(ratio >= 4.5, "ink on hero \(name): \(ratio)")
        }
    }

    static let studioSurfaces: [(String, Color)] = [("cream", .studioCream), ("paper", .studioPaper), ("sage", .studioSage)]

    @Test(arguments: appearances)
    func studioTextReadsOnEveryStudioSurface(style: Appearance) {
        for (name, surface) in Self.studioSurfaces {
            for (textName, text) in [("ink", Color.studioInk), ("soft ink", .studioInkSoft)] {
                let ratio = contrast(text, surface, style)
                #expect(ratio >= 4.5, "\(textName) on \(name): \(ratio)")
            }
        }
        for (name, surface) in Self.studioSurfaces.prefix(2) {
            let red = contrast(.studioRed, surface, style)
            #expect(red >= 4.5, "red on \(name): \(red)")
        }
        let marker = contrast(.studioInk, .studioLilac, style)
        #expect(marker >= 4.5, "ink on lilac: \(marker)")
        let sky = contrast(.studioInk, .studioSky, style)
        #expect(sky >= 4.5, "ink on sky: \(sky)")
        let filled = contrast(.studioCream, .studioInk, style)
        #expect(filled >= 4.5, "cream on ink: \(filled)")
    }

    @Test(arguments: appearances)
    func studioStarsReadOnTheSheet(style: Appearance) {
        for (name, surface) in Self.studioSurfaces.prefix(2) {
            let ratio = contrast(.studioGold, surface, style)
            #expect(ratio >= 3, "gold on \(name): \(ratio)")
        }
    }

    /// Covers picked from very dark, very light and saturated images, and the no-accent fallback.
    static let coverAccents: [(String, Color)] = [
        ("near black", Color(uiColor: UIColor(hex: 0x121212))), ("white", Color(uiColor: UIColor(hex: 0xFFFFFF))),
        ("red", Color(uiColor: UIColor(hex: 0xD02020))), ("yellow", Color(uiColor: UIColor(hex: 0xF0D020))),
        ("blue", Color(uiColor: UIColor(hex: 0x1030C0))), ("fallback", .studioInkSoft),
    ]

    @Test(arguments: appearances)
    func inkReadsOnACoverWithoutAnImage(style: Appearance) {
        for (name, accent) in Self.coverAccents {
            let ratio = contrast(.studioInk, .studioCoverFace(accent), style)
            #expect(ratio >= 4.5, "ink on the \(name) placeholder: \(ratio)")
        }
        let ribbon = contrast(.studioRed, .studioCream, style)
        #expect(ribbon >= 3, "ribbon on cream: \(ribbon)")
    }

    @Test func increaseContrastNeverWeakensInk() {
        for (name, surface) in Self.surfaces {
            for style in [UIUserInterfaceStyle.light, .dark] {
                let normal = contrast(.ink, surface, Appearance(style: style, contrast: .normal))
                let boosted = contrast(.ink, surface, Appearance(style: style, contrast: .high))
                #expect(boosted >= normal, "ink on \(name): \(normal) to \(boosted)")
            }
        }
    }

    private func contrast(_ a: Color, _ b: Color, _ style: Appearance) -> Double {
        let la = luminance(a, style)
        let lb = luminance(b, style)
        return (max(la, lb) + 0.05) / (min(la, lb) + 0.05)
    }

    private func luminance(_ color: Color, _ style: Appearance) -> Double {
        let resolved = UIColor(color).resolvedColor(with: style.traits)
        var red: CGFloat = 0
        var green: CGFloat = 0
        var blue: CGFloat = 0
        var alpha: CGFloat = 0
        resolved.getRed(&red, green: &green, blue: &blue, alpha: &alpha)
        func linear(_ channel: CGFloat) -> Double {
            let c = Double(channel)
            return c <= 0.03928 ? c / 12.92 : pow((c + 0.055) / 1.055, 2.4)
        }
        return 0.2126 * linear(red) + 0.7152 * linear(green) + 0.0722 * linear(blue)
    }
}
