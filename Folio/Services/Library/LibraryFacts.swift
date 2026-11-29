import Foundation
import OSLog
import SwiftData

/// What the library knows about its books beyond the `Book` itself: the rating of the last read-through and the tags
/// and content warnings from the book data. Loaded once per refresh so rows never fetch.
struct LibraryFacts {
    struct Traits {
        var tags: Set<String> = []
        var warnings: Set<String> = []
    }

    /// Stars of each book's latest finished read-through, for those the person rated.
    var ratings: [UUID: Double] = [:]
    var traits: [UUID: Traits] = [:]
    /// The tags and warnings the filter menu offers, most common first.
    var tagOptions: [String] = []
    var warningOptions: [String] = []

    static let empty = LibraryFacts()

    @MainActor
    static func load(context: ModelContext) -> LibraryFacts {
        let interval = AppLog.signposter.beginInterval("Library facts")
        defer { AppLog.signposter.endInterval("Library facts", interval) }
        var facts = LibraryFacts()
        facts.ratings = ratings(context: context)
        facts.loadTraits(context: context)
        return facts
    }

    private static let optionLimit = 20

    /// Tags and warnings from every source that found the book, merged and lowercase.
    @MainActor
    private mutating func loadTraits(context: ModelContext) {
        let fetch = FetchDescriptor<BookDataSnapshot>(predicate: #Predicate { $0.isFound })
        let snapshots: [BookDataSnapshot]
        do {
            snapshots = try context.fetch(fetch)
        } catch {
            AppLog.data.error("Library book data fetch failed: \(error.localizedDescription, privacy: .public)")
            return
        }
        for snapshot in snapshots {
            var found = traits[snapshot.bookID] ?? Traits()
            found.tags.formUnion(snapshot.tags.map(Self.normalized).filter { !$0.isEmpty })
            found.warnings.formUnion(snapshot.warnings.map { Self.normalized($0.name) }.filter { !$0.isEmpty })
            traits[snapshot.bookID] = found
        }
        tagOptions = Self.mostCommon(traits.values.map(\.tags))
        warningOptions = Self.mostCommon(traits.values.map(\.warnings))
    }

    private static func normalized(_ text: String) -> String {
        text.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
    }

    /// The values found on the most books, ties in alphabetical order, cut to what a menu can show.
    private static func mostCommon(_ perBook: [Set<String>]) -> [String] {
        var counts: [String: Int] = [:]
        for values in perBook { for value in values { counts[value, default: 0] += 1 } }
        let ranked = counts.sorted { $0.value == $1.value ? $0.key < $1.key : $0.value > $1.value }
        return ranked.prefix(optionLimit).map(\.key)
    }

    /// Each book's latest finished read-through decides, the same one its detail screen shows.
    @MainActor
    private static func ratings(context: ModelContext) -> [UUID: Double] {
        var fetch = FetchDescriptor<ReadingSession>(predicate: #Predicate { $0.finishedAt != nil })
        fetch.sortBy = [SortDescriptor(\.finishedAt, order: .reverse)]
        do {
            var seen = Set<UUID>()
            var ratings: [UUID: Double] = [:]
            for session in try context.fetch(fetch) where seen.insert(session.bookID).inserted && session.rating > 0 {
                ratings[session.bookID] = session.stars
            }
            return ratings
        } catch {
            AppLog.data.error("Library ratings fetch failed: \(error.localizedDescription, privacy: .public)")
            return [:]
        }
    }
}
