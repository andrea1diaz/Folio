import Foundation
import OSLog
import SwiftData

/// The stored snapshots of a book's public data.
enum BookDataStore {
    /// The book's snapshots in the order of the sources.
    @MainActor
    static func snapshots(for bookID: UUID, context: ModelContext) -> [BookDataSnapshot] {
        let fetch = FetchDescriptor<BookDataSnapshot>(predicate: #Predicate { $0.bookID == bookID })
        do {
            let order = BookDataSource.allCases
            return try context.fetch(fetch).sorted { (order.firstIndex(of: $0.source) ?? 0) < (order.firstIndex(of: $1.source) ?? 0) }
        } catch {
            AppLog.data.error("Book data fetch failed: \(error.localizedDescription, privacy: .public)")
            return []
        }
    }

    /// Replaces the snapshot of every source that answered. A source that couldn't be reached keeps what it had.
    @MainActor
    static func store(_ results: [BookDataSource: BookDataOutcome], for bookID: UUID, context: ModelContext, at date: Date = .now) {
        let existing = snapshots(for: bookID, context: context)
        for (source, outcome) in results {
            let data: FetchedBookData?
            switch outcome {
            case .found(let found): data = found
            case .notFound: data = nil
            case .needsToken, .tokenRejected, .failed: continue
            }
            existing.filter { $0.source == source }.forEach(context.delete)
            context.insert(BookDataSnapshot(bookID: bookID, source: source, data: data, fetchedAt: date))
        }
        context.saveOrLog()
    }

    @MainActor
    static func deleteAll(for bookID: UUID, context: ModelContext) throws {
        try context.delete(model: BookDataSnapshot.self, where: #Predicate { $0.bookID == bookID })
    }
}
