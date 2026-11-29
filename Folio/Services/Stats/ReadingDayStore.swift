import Foundation
import OSLog
import SwiftData

/// Reads and adds to the reading time kept per book and day.
enum ReadingDayStore {
    /// Adds a sitting to the book's row for that day, making the row when it's the first sitting of the day.
    @MainActor
    static func add(
        seconds: Int, pages: Int, progress: Double, bookID: UUID, on date: Date = .now, calendar: Calendar = .current,
        context: ModelContext
    ) {
        guard seconds > 0 || pages > 0 else { return }
        let day = calendar.startOfDay(for: date)
        var fetch = FetchDescriptor<ReadingDay>(predicate: #Predicate { $0.bookID == bookID && $0.day == day })
        fetch.fetchLimit = 1
        let row: ReadingDay
        do {
            if let existing = try context.fetch(fetch).first {
                row = existing
            } else {
                row = ReadingDay(bookID: bookID, day: day)
                context.insert(row)
            }
        } catch {
            AppLog.data.error("Reading day fetch failed: \(error.localizedDescription, privacy: .public)")
            return
        }
        row.seconds += seconds
        row.pages += pages
        row.progress += progress
        context.saveOrLog()
    }

    /// Every day read since the date, or every day ever when it's nil.
    @MainActor
    static func records(since date: Date?, context: ModelContext) -> [DayRecord] {
        let start = date ?? .distantPast
        return fetch(FetchDescriptor<ReadingDay>(predicate: #Predicate { $0.day >= start }), context: context)
    }

    @MainActor
    static func records(for bookID: UUID, context: ModelContext) -> [DayRecord] {
        fetch(FetchDescriptor<ReadingDay>(predicate: #Predicate { $0.bookID == bookID }), context: context)
    }

    @MainActor
    static func deleteAll(for bookID: UUID, context: ModelContext) throws {
        try context.delete(model: ReadingDay.self, where: #Predicate { $0.bookID == bookID })
    }

    @MainActor
    private static func fetch(_ descriptor: FetchDescriptor<ReadingDay>, context: ModelContext) -> [DayRecord] {
        do {
            return try context.fetch(descriptor).map {
                DayRecord(bookID: $0.bookID, day: $0.day, seconds: $0.seconds, pages: $0.pages, progress: $0.progress)
            }
        } catch {
            AppLog.data.error("Reading days fetch failed: \(error.localizedDescription, privacy: .public)")
            return []
        }
    }
}
