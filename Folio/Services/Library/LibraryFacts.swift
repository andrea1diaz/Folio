import Foundation
import OSLog
import SwiftData

/// What the library knows about its books beyond the `Book` itself: the rating of the last read-through and the tags,
/// moods, content warnings and spice from the book data. Loaded once per refresh so rows never fetch.
struct LibraryFacts {
    struct Traits {
        var tags: Set<String> = []
        var moods: Set<String> = []
        var warnings: Set<String> = []
        var spice: Set<String> = []
    }

    /// Stars of each book's latest finished read-through, for those the person rated.
    var ratings: [UUID: Double] = [:]
    var traits: [UUID: Traits] = [:]
    /// Books some source was asked about, whether or not it found them.
    var lookedUp: Set<UUID> = []
    /// What the filter menu offers, most common first.
    var tagOptions: [String] = []
    var moodOptions: [String] = []
    var warningOptions: [String] = []
    var spiceOptions: [String] = []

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

    /// Tags, moods, warnings and spice from every source that found the book, merged and lowercase.
    @MainActor
    private mutating func loadTraits(context: ModelContext) {
        let found: [BookDataSnapshot]
        let missing: [BookDataSnapshot]
        do {
            let known = BookDataStore.knownSources
            found = try context.fetch(FetchDescriptor<BookDataSnapshot>(predicate: #Predicate { $0.isFound && known.contains($0.sourceRaw) }))
            missing = try context.fetch(FetchDescriptor<BookDataSnapshot>(predicate: #Predicate { !$0.isFound && known.contains($0.sourceRaw) }))
        } catch {
            AppLog.data.error("Library book data fetch failed: \(error.localizedDescription, privacy: .public)")
            return
        }
        traits = Self.merged(found)
        lookedUp = Set((found + missing).map(\.bookID))
        tagOptions = Self.mostCommon(traits.values.map(\.tags))
        moodOptions = Self.mostCommon(traits.values.map(\.moods))
        warningOptions = Self.mostCommon(traits.values.map(\.warnings))
        spiceOptions = Self.mostCommon(traits.values.map(\.spice))
    }

    /// Each book's traits from the sources that found it, for a screen that needs only those.
    @MainActor
    static func traits(context: ModelContext) -> [UUID: Traits] {
        let known = BookDataStore.knownSources
        do {
            return merged(try context.fetch(FetchDescriptor<BookDataSnapshot>(predicate: #Predicate { $0.isFound && known.contains($0.sourceRaw) })))
        } catch {
            AppLog.data.error("Book traits fetch failed: \(error.localizedDescription, privacy: .public)")
            return [:]
        }
    }

    private static func merged(_ found: [BookDataSnapshot]) -> [UUID: Traits] {
        var traits: [UUID: Traits] = [:]
        for snapshot in found {
            var book = traits[snapshot.bookID] ?? Traits()
            book.tags.formUnion(normalized(snapshot.tags))
            book.moods.formUnion(normalized(snapshot.moods))
            book.warnings.formUnion(normalized(snapshot.warnings.map(\.name)))
            book.spice.formUnion(normalized([snapshot.spice]))
            traits[snapshot.bookID] = book
        }
        return traits
    }

    /// How a tag, mood, warning or spice level is kept for filtering.
    nonisolated static func normalized(_ text: String) -> String {
        text.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
    }

    private static func normalized(_ texts: [String]) -> [String] {
        texts.map(normalized).filter { !$0.isEmpty }
    }

    /// The values found on the most books, ties in alphabetical order, cut to what a menu can show.
    private static func mostCommon(_ perBook: [Set<String>]) -> [String] {
        RankedCounts.make(perBook).prefix(optionLimit).map(\.value)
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
