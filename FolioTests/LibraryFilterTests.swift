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

    @Test func countAddsBothKindsOfChoice() {
        #expect(LibraryFilter(tags: ["a", "b"], hiddenWarnings: ["c"]).count == 3)
    }
}
