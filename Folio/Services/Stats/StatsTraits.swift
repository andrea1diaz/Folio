import Foundation

/// The moods and tags most common among a period's finished books, from the book data already stored.
struct StatsTraits: Equatable {
    struct Count: Equatable, Identifiable {
        /// Lowercase, as `LibraryFacts` keeps it.
        var name: String
        var books: Int

        var id: String { name }
    }

    static let limit = 5

    var moods: [Count] = []
    var tags: [Count] = []

    var isEmpty: Bool { moods.isEmpty && tags.isEmpty }

    static func make(books: Set<UUID>, traits: [UUID: LibraryFacts.Traits]) -> StatsTraits {
        let found = books.compactMap { traits[$0] }
        return StatsTraits(moods: mostCommon(found.map(\.moods)), tags: mostCommon(found.map(\.tags)))
    }

    private static func mostCommon(_ perBook: [Set<String>]) -> [Count] {
        RankedCounts.make(perBook).prefix(limit).map { Count(name: $0.value, books: $0.count) }
    }
}
