import Foundation
import OSLog
import SwiftData

/// Reads the finished read-throughs the stats are counted from.
enum StatsLoader {
    @MainActor
    static func records(context: ModelContext) -> [ReadRecord] {
        let fetch = FetchDescriptor<ReadingSession>(predicate: #Predicate { $0.finishedAt != nil })
        do {
            return try context.fetch(fetch).compactMap { session in
                session.finishedAt.map { ReadRecord(bookID: session.bookID, startedAt: session.startedAt, finishedAt: $0, rating: session.stars) }
            }
        } catch {
            AppLog.data.error("Stats fetch failed: \(error.localizedDescription, privacy: .public)")
            return []
        }
    }
}
