import Foundation
import Testing

@testable import Folio

@MainActor
struct StatsTraitsTests {
    @Test func countsOnlyTheGivenBooksMostCommonFirstTiesAlphabetical() {
        let first = UUID()
        let second = UUID()
        let unread = UUID()
        let traits: [UUID: LibraryFacts.Traits] = [
            first: LibraryFacts.Traits(tags: ["fantasy", "romance"], moods: ["dark"]),
            second: LibraryFacts.Traits(tags: ["fantasy", "mystery"], moods: ["tense"]),
            unread: LibraryFacts.Traits(tags: ["horror"], moods: ["dark"]),
        ]

        let counted = StatsTraits.make(books: [first, second], traits: traits)

        #expect(counted.tags.map(\.name) == ["fantasy", "mystery", "romance"])
        #expect(counted.tags.first?.books == 2)
        #expect(counted.moods.map(\.name) == ["dark", "tense"])
        #expect(counted.moods.first?.books == 1)
    }

    @Test func keepsAtMostTheLimitAndIsEmptyWithoutData() {
        let book = UUID()
        let many = Set((1...8).map { "tag \($0)" })

        #expect(StatsTraits.make(books: [book], traits: [book: LibraryFacts.Traits(tags: many)]).tags.count == StatsTraits.limit)
        #expect(StatsTraits.make(books: [book], traits: [:]).isEmpty)
    }
}
