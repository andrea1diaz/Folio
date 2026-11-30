import SwiftUI

/// SF Rounded where the eye lands first (titles, numbers, chips, capsule buttons), body text
/// stays SF. Every token is a text style, so it scales with Dynamic Type.
extension Font {
    /// A tab or screen's large title.
    static let tabTitle = Font.system(.largeTitle, design: .rounded, weight: .bold)
    /// Card, section and shelf titles ("Currently reading").
    static let cardTitle = Font.system(.title3, design: .rounded, weight: .semibold)
    /// A book's title under its cover or on a list row.
    static let rowTitle = Font.system(.subheadline, design: .rounded, weight: .semibold)
    /// Chips, pills and small labels drawn on a capsule.
    static let chip = Font.system(.caption, design: .rounded, weight: .semibold)
    /// The label of a filled capsule button.
    static let capsuleButton = Font.system(.subheadline, design: .rounded, weight: .semibold)

    // MARK: - Studio, the book details and library screens
    /// The book's title, a serif display.
    static let studioTitle = Font.system(.largeTitle, design: .serif)
    /// Section headings such as "Synopsis".
    static let studioHeading = Font.system(.title2, design: .serif)
    /// Numbers in the reading strip.
    static let studioNumber = Font.system(.title3, design: .serif)
    /// The author line under the title.
    static let studioByline = Font.system(.body, design: .serif).italic()
    /// A book's title under its cover in the library.
    static let studioRowTitle = Font.system(.subheadline, design: .serif, weight: .semibold)
    /// The author under a cover in the library.
    static let studioRowByline = Font.system(.footnote, design: .serif).italic()
    /// Small uppercase typewriter labels, used through `StudioLabel`.
    static let studioLabel = Font.system(.caption, design: .monospaced)
}
