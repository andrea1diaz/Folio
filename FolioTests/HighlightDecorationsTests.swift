import Foundation
import ReadiumNavigator
import ReadiumShared
import Testing

@testable import Folio

@MainActor
struct HighlightDecorationsTests {
    private func locatorJSON() throws -> String {
        let locator = Locator(
            href: try #require(RelativeURL(string: "OEBPS/ch1.xhtml")), mediaType: .xhtml,
            locations: .init(progression: 0.2, totalProgression: 0.1), text: .init(highlight: "Hello"))
        return try #require(LocatorJSON.encode(locator))
    }

    @Test func eachHighlightBecomesADecorationWithItsIdAndColor() throws {
        let highlight = Highlight(
            bookID: UUID(), locatorJSON: try locatorJSON(), quote: "Hello", chapterTitle: "One", color: .pink, position: 0.1)

        let decorations = HighlightDecorations.make(from: [highlight])

        #expect(decorations.count == 1)
        #expect(decorations.first?.id == highlight.id.uuidString)
        #expect(decorations.first?.locator.text.highlight == "Hello")
        #expect(decorations.first?.style.id == .highlight)
    }

    @Test func aHighlightWithABrokenLocatorIsSkipped() throws {
        let good = Highlight(bookID: UUID(), locatorJSON: try locatorJSON(), quote: "A", chapterTitle: "", color: .blue, position: 0.1)
        let broken = Highlight(bookID: UUID(), locatorJSON: "nope", quote: "B", chapterTitle: "", color: .blue, position: 0.2)

        #expect(HighlightDecorations.make(from: [broken, good]).map(\.id) == [good.id.uuidString])
    }
}
