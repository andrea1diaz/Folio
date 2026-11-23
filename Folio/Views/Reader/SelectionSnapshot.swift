import CoreGraphics
import Foundation
import ReadiumNavigator
import ReadiumShared

/// A text selection as plain values, so the SwiftUI side never holds a Readium type.
struct SelectionSnapshot: Equatable {
    let locatorJSON: String
    let quote: String
    let href: String
    let title: String?
    let position: Double
    /// Where the selection is on screen, in the reader's coordinates.
    let frame: CGRect?

    init(locatorJSON: String, quote: String, href: String, title: String?, position: Double, frame: CGRect?) {
        self.locatorJSON = locatorJSON
        self.quote = quote
        self.href = href
        self.title = title
        self.position = position
        self.frame = frame
    }

    init?(_ selection: Selection) {
        let quote = selection.locator.text.highlight?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        guard !quote.isEmpty, let json = LocatorJSON.encode(selection.locator) else { return nil }
        locatorJSON = json
        self.quote = quote
        href = selection.locator.href.string
        title = selection.locator.title
        position = selection.locator.locations.totalProgression ?? 0
        frame = selection.frame
    }
}
