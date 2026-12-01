import Testing

@testable import Folio

@MainActor
struct TableOfContentsTests {
    private let entries = [
        ContentsEntry(id: 0, title: "One", depth: 0, href: "ch1.xhtml", locatorJSON: "one", position: 0),
        ContentsEntry(id: 1, title: "One, part two", depth: 1, href: "ch1.xhtml", locatorJSON: "one-b", position: 0),
        ContentsEntry(id: 2, title: "Two", depth: 0, href: "ch2.xhtml", locatorJSON: "two", position: 0.4),
        ContentsEntry(id: 3, title: "Two, an aside", depth: 1, href: "ch2b.xhtml", locatorJSON: "two-b", position: 0.55),
        ContentsEntry(id: 4, title: "Three", depth: 0, href: "ch3.xhtml", locatorJSON: "three", position: 0.7),
    ]

    @Test func theChapterNameIsReadiumsTitleElseTheFilesEntry() {
        #expect(TableOfContents.chapterTitle(title: "From Readium", href: "ch2.xhtml", in: entries) == "From Readium")
        #expect(TableOfContents.chapterTitle(title: "", href: "ch2.xhtml", in: entries) == "Two")
        #expect(TableOfContents.chapterTitle(title: nil, href: "nope.xhtml", in: entries).isEmpty)
    }

    @Test func theNextChapterIsTheNextEntryInAnotherFile() {
        #expect(TableOfContents.neighbor(of: "ch1.xhtml", in: entries, forward: true)?.title == "Two")
        #expect(TableOfContents.neighbor(of: "ch2.xhtml", in: entries, forward: true)?.title == "Two, an aside")
        #expect(TableOfContents.neighbor(of: "ch3.xhtml", in: entries, forward: true) == nil)
    }

    @Test func thePreviousChapterIsTheStartOfTheFileBefore() {
        #expect(TableOfContents.neighbor(of: "ch2.xhtml", in: entries, forward: false)?.title == "One")
        #expect(TableOfContents.neighbor(of: "ch3.xhtml", in: entries, forward: false)?.title == "Two, an aside")
        #expect(TableOfContents.neighbor(of: "ch1.xhtml", in: entries, forward: false) == nil)
        #expect(TableOfContents.neighbor(of: "nope.xhtml", in: entries, forward: true) == nil)
    }

    @Test func aPlaceInTheBookBelongsToTheLastChapterStartingBeforeIt() {
        #expect(TableOfContents.entry(at: 0.1, in: entries)?.title == "One")
        #expect(TableOfContents.entry(at: 0.4, in: entries)?.title == "Two")
        #expect(TableOfContents.entry(at: 0.6, in: entries)?.title == "Two, an aside")
        #expect(TableOfContents.entry(at: 1, in: entries)?.title == "Three")
    }

    @Test func entriesWithoutAPositionAreSkipped() {
        let unknown = [ContentsEntry(id: 0, title: "One", depth: 0, href: "ch1.xhtml", locatorJSON: "")]

        #expect(TableOfContents.entry(at: 0.5, in: unknown) == nil)
        #expect(TableOfContents.chapterStarts(in: unknown).isEmpty)
    }

    @Test func theScrubberTicksAreTheTopLevelChapterStartsAfterTheBeginning() {
        #expect(TableOfContents.chapterStarts(in: entries) == [0.4, 0.7])
    }
}
