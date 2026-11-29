import Foundation
import OSLog
import SwiftData

/// What the library shows of the stats: the week card and the time left in the Continue book.
enum HomeStats {
    @MainActor
    static func summary(goal: Int, context: ModelContext) -> StatsSummary {
        let interval = AppLog.signposter.beginInterval("Home stats")
        defer { AppLog.signposter.endInterval("Home stats", interval) }
        return StatsSummary.make(
            days: ReadingDayStore.records(since: nil, context: context), finishedAt: StatsLoader.records(context: context).map(\.finishedAt),
            goal: goal)
    }

    /// Seconds the book still needs at its pace, nil until enough of it was read.
    @MainActor
    static func timeLeft(for book: Book?, context: ModelContext) -> Int? {
        book.flatMap { BookPace(ReadingDayStore.records(for: $0.id, context: context)).secondsLeft(at: $0.progress) }
    }
}
