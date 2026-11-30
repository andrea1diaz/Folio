import Testing

@testable import Folio

@MainActor
struct LibraryFilterTests {
    @Test func aNewFilterIsOffAndMatchesEverything() {
        let filter = LibraryFilter()

        #expect(!filter.isActive)
        #expect(filter.matches(nil))
        #expect(filter.matches(LibraryFacts.Traits(tags: ["fantasy"], warnings: ["death"])))
    }

    @Test func tagsNeedAtLeastOneMatchAndABookWithoutDataFails() {
        let filter = LibraryFilter(tags: ["fantasy", "romance"])

        #expect(filter.isActive)
        #expect(filter.matches(LibraryFacts.Traits(tags: ["romance"], warnings: [])))
        #expect(!filter.matches(LibraryFacts.Traits(tags: ["thriller"], warnings: [])))
        #expect(!filter.matches(nil))
    }

    @Test func warningsHideBooksThatHaveThemAndKeepBooksWithoutData() {
        let filter = LibraryFilter(hiddenWarnings: ["death"])

        #expect(!filter.matches(LibraryFacts.Traits(tags: [], warnings: ["death", "violence"])))
        #expect(filter.matches(LibraryFacts.Traits(tags: [], warnings: ["violence"])))
        #expect(filter.matches(nil))
    }

    @Test func countAddsEveryKindOfChoice() {
        #expect(LibraryFilter(tags: ["a", "b"], moods: ["d"], hiddenWarnings: ["c"], hiddenSpice: ["e"]).count == 5)
    }

    @Test func moodsAndTagsMustBothMatchAndEachKeepsAnyOfItsChoices() {
        let filter = LibraryFilter(tags: ["fantasy"], moods: ["dark", "tense"])
        let darkFantasy = LibraryFacts.Traits(tags: ["fantasy"], moods: ["dark"])

        #expect(filter.matches(darkFantasy))
        #expect(!filter.matches(LibraryFacts.Traits(tags: ["fantasy"], moods: ["cozy"])))
        #expect(!filter.matches(LibraryFacts.Traits(tags: ["thriller"], moods: ["dark"])))
        #expect(!LibraryFilter(moods: ["dark"]).matches(nil))
    }

    @Test func hiddenSpiceDropsThoseBooksAndKeepsBooksWithoutData() {
        let filter = LibraryFilter(hiddenSpice: ["spicy"])

        #expect(!filter.matches(LibraryFacts.Traits(spice: ["spicy"])))
        #expect(filter.matches(LibraryFacts.Traits(spice: ["mild"])))
        #expect(filter.matches(nil))
        #expect(filter.isActive)
    }

    @Test func spokenValueNamesTheSortAndCountsTheFilters() {
        #expect(LibraryFilter().spokenValue(sort: .recommended) == "")
        #expect(LibraryFilter(moods: ["dark"]).spokenValue(sort: .recommended) == "1 filter on")
        #expect(LibraryFilter(tags: ["a"], hiddenSpice: ["b"]).spokenValue(sort: .title) == "Sorted by title, 2 filters on")
    }
}
