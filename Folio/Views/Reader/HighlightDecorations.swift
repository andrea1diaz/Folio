import ReadiumNavigator
import ReadiumShared
import SwiftUI
import UIKit

/// The highlights of a book as Readium decorations, which the navigator draws and diffs.
enum HighlightDecorations {
    static let group = "annotation"

    static func make(from highlights: [Highlight]) -> [Decoration] {
        highlights.compactMap { highlight in
            guard let locator = LocatorJSON.decode(highlight.locatorJSON) else { return nil }
            return Decoration(
                id: highlight.id.uuidString, locator: locator,
                style: .highlight(tint: UIColor(highlight.color.color), isActive: false))
        }
    }
}
