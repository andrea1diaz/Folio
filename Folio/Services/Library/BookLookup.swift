import Foundation
import OSLog
import SwiftData

/// Finds books by predicate for the places that don't hold a `Book`: Siri, Shortcuts and the router.
enum BookLookup {
    static let limit = 20

    @MainActor
    static func book(id: UUID, context: ModelContext) -> Book? {
        var fetch = FetchDescriptor<Book>(predicate: #Predicate { $0.id == id })
        fetch.fetchLimit = 1
        return run(fetch, context: context).first
    }

    /// Books whose title contains the text, newest first.
    @MainActor
    static func books(titled text: String, context: ModelContext) -> [Book] {
        var fetch = FetchDescriptor<Book>(
            predicate: #Predicate { $0.title.localizedStandardContains(text) }, sortBy: [SortDescriptor(\.addedAt, order: .reverse)])
        fetch.fetchLimit = limit
        return run(fetch, context: context)
    }

    /// The books to suggest: opened most recently first, then the newest added.
    @MainActor
    static func recent(context: ModelContext) -> [Book] {
        var fetch = FetchDescriptor<Book>(sortBy: [SortDescriptor(\.lastOpenedAt, order: .reverse), SortDescriptor(\.addedAt, order: .reverse)])
        fetch.fetchLimit = limit
        return run(fetch, context: context)
    }

    /// The book to continue: the unfinished one opened most recently, nil when none was ever opened.
    @MainActor
    static func current(context: ModelContext) -> Book? {
        let finished = ReadingStatus.finished.rawValue
        var fetch = FetchDescriptor<Book>(
            predicate: #Predicate { $0.statusRaw != finished && $0.lastOpenedAt != nil },
            sortBy: [SortDescriptor(\.lastOpenedAt, order: .reverse)])
        fetch.fetchLimit = 1
        return run(fetch, context: context).first
    }

    @MainActor
    private static func run(_ fetch: FetchDescriptor<Book>, context: ModelContext) -> [Book] {
        do {
            return try context.fetch(fetch)
        } catch {
            AppLog.data.error("Book lookup failed: \(error.localizedDescription, privacy: .public)")
            return []
        }
    }
}
