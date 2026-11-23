import Foundation
import ReadiumShared
import Testing

@testable import Folio

@MainActor
struct BookReaderServicesTests {
    private final class BundleToken {}

    private func openFixture() async throws -> Publication {
        let url = try #require(Bundle(for: BundleToken.self).url(forResource: "minimal", withExtension: "epub"))
        return try await PublicationLoader.open(url)
    }

    @Test func nestedChaptersFlattenInReadingOrderWithTheirDepth() {
        let links = [
            Link(href: "a.xhtml", title: "A", children: [Link(href: "a1.xhtml", title: "A1"), Link(href: "a2.xhtml", title: "A2")]),
            Link(href: "b.xhtml", title: "B"),
        ]

        let flat = TableOfContents.flatten(links)

        #expect(flat.map(\.link.title) == ["A", "A1", "A2", "B"])
        #expect(flat.map(\.depth) == [0, 1, 1, 0])
    }

    @Test func theContentsOfABookListItsChapters() async throws {
        let entries = await TableOfContents.entries(of: try openFixture())

        #expect(entries.map(\.title) == ["One"])
        #expect(entries.first?.href.hasSuffix("ch1.xhtml") == true)
    }

    @Test func searchFindsAWordInTheBook() async throws {
        let publication = try await openFixture()

        let hits = await BookSearch.hits(for: "Hello", in: publication)

        #expect(hits.count == 1)
        #expect(hits.first?.match == "Hello")
    }

    @Test func searchFindsNothingForAMissingWordOrAnEmptyQuery() async throws {
        let publication = try await openFixture()

        #expect(await BookSearch.hits(for: "zebra", in: publication).isEmpty)
        #expect(await BookSearch.hits(for: "   ", in: publication).isEmpty)
    }

    @Test func contextAroundAMatchIsShortened() {
        let long = String(repeating: "a", count: 200)

        #expect(BookSearch.tail(long).count == 48)
        #expect(BookSearch.head(long).count == 48)
        #expect(BookSearch.head(nil).isEmpty)
    }

    @Test func aSavedPositionSurvivesAJsonRoundTrip() throws {
        let locator = Locator(
            href: try #require(RelativeURL(string: "OEBPS/ch1.xhtml")), mediaType: .xhtml,
            locations: .init(progression: 0.4, totalProgression: 0.25))

        let json = try #require(LocatorJSON.encode(locator))
        let restored = try #require(LocatorJSON.decode(json))

        #expect(restored.href.string == locator.href.string)
        #expect(restored.locations.progression == 0.4)
        #expect(restored.locations.totalProgression == 0.25)
    }

    @Test func aBrokenLocatorReadsAsNothing() {
        #expect(LocatorJSON.decode("not json") == nil)
    }

    @Test func aMissingOrBlankChapterTitleReadsAsUntitled() {
        #expect(TableOfContents.displayTitle(nil) == "Untitled")
        #expect(TableOfContents.displayTitle("  \n") == "Untitled")
        #expect(TableOfContents.displayTitle(" One ") == "One")
    }

    @Test func turningTowardTheRightGoesForwardOnlyInALeftToRightBook() {
        #expect(ReaderController.isForward(toRight: true, isRightToLeft: false))
        #expect(!ReaderController.isForward(toRight: false, isRightToLeft: false))
        #expect(!ReaderController.isForward(toRight: true, isRightToLeft: true))
        #expect(ReaderController.isForward(toRight: false, isRightToLeft: true))
    }

    @Test func aChapterTitleIsFoundByItsFile() {
        let entries = [
            ContentsEntry(id: 0, title: "One", depth: 0, href: "ch1.xhtml", locatorJSON: ""),
            ContentsEntry(id: 1, title: "One, part two", depth: 1, href: "ch1.xhtml", locatorJSON: ""),
            ContentsEntry(id: 2, title: "Two", depth: 0, href: "ch2.xhtml", locatorJSON: ""),
        ]

        #expect(TableOfContents.title(forHref: "ch1.xhtml", in: entries) == "One")
        #expect(TableOfContents.title(forHref: "ch2.xhtml", in: entries) == "Two")
        #expect(TableOfContents.title(forHref: "nope.xhtml", in: entries) == nil)
    }
}
