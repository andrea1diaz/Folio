import Foundation
import OSLog
import SwiftData

/// The reading log: one `ReadingSession` per read-through of a book, with its dates, rating and review.
enum ReadingLog {
    static let ratingRange = 0.0...5.0

    /// The book's read-throughs, newest first.
    @MainActor
    static func sessions(for bookID: UUID, context: ModelContext) -> [ReadingSession] {
        var fetch = FetchDescriptor<ReadingSession>(predicate: #Predicate { $0.bookID == bookID })
        fetch.sortBy = [SortDescriptor(\.finishedAt, order: .reverse), SortDescriptor(\.startedAt, order: .reverse)]
        do {
            let all = try context.fetch(fetch)
            // A read still going has no finish date and goes first.
            return all.filter(\.isOpen) + all.filter { !$0.isOpen }
        } catch {
            AppLog.data.error("Reading log fetch failed: \(error.localizedDescription, privacy: .public)")
            return []
        }
    }

    /// Starts a read-through unless one is already going.
    @MainActor
    @discardableResult
    static func startIfNeeded(for book: Book, context: ModelContext, at date: Date = .now) -> ReadingSession {
        if let open = openSession(for: book.id, context: context) { return open }
        let session = ReadingSession(bookID: book.id, startedAt: date)
        context.insert(session)
        context.saveOrLog()
        return session
    }

    /// Ends the read-through that is going, or records a finished one when the book was marked finished by hand.
    @MainActor
    @discardableResult
    static func finish(_ book: Book, context: ModelContext, at date: Date = .now) -> ReadingSession {
        let session = openSession(for: book.id, context: context) ?? ReadingSession(bookID: book.id)
        session.finishedAt = date
        if session.modelContext == nil { context.insert(session) }
        context.saveOrLog()
        return session
    }

    /// The most recent finished read-through, which holds the rating the detail screen shows.
    @MainActor
    static func latestFinished(for bookID: UUID, context: ModelContext) -> ReadingSession? {
        sessions(for: bookID, context: context).first { !$0.isOpen }
    }

    /// The read-through to rate, recording a finished one for a book that was finished before the log existed.
    @MainActor
    static func latestFinishedOrRecord(for book: Book, context: ModelContext) -> ReadingSession {
        latestFinished(for: book.id, context: context) ?? finish(book, context: context)
    }

    @MainActor
    static func save(stars rating: Double, review: String, in session: ReadingSession, context: ModelContext) {
        let clamped = min(max(rating, ratingRange.lowerBound), ratingRange.upperBound)
        session.rating = Int((clamped * 2).rounded())
        session.review = review.trimmingCharacters(in: .whitespacesAndNewlines)
        context.saveOrLog()
    }

    /// A book marked unread starts over: a read-through still going is dropped, finished ones stay in the log.
    @MainActor
    static func dropOpenSession(for bookID: UUID, context: ModelContext) {
        guard let open = openSession(for: bookID, context: context) else { return }
        context.delete(open)
        context.saveOrLog()
    }

    @MainActor
    static func deleteAll(for bookID: UUID, context: ModelContext) throws {
        try context.delete(model: ReadingSession.self, where: #Predicate { $0.bookID == bookID })
    }

    /// Whole days from start to finish, nil when the start wasn't seen or the dates are the wrong way round.
    nonisolated static func days(from start: Date?, to finish: Date?, calendar: Calendar = .current) -> Int? {
        guard let start, let finish, finish >= start else { return nil }
        let days = calendar.dateComponents([.day], from: calendar.startOfDay(for: start), to: calendar.startOfDay(for: finish)).day
        return days
    }

    @MainActor
    private static func openSession(for bookID: UUID, context: ModelContext) -> ReadingSession? {
        var fetch = FetchDescriptor<ReadingSession>(predicate: #Predicate { $0.bookID == bookID && $0.finishedAt == nil })
        fetch.fetchLimit = 1
        do {
            return try context.fetch(fetch).first
        } catch {
            AppLog.data.error("Reading log fetch failed: \(error.localizedDescription, privacy: .public)")
            return nil
        }
    }
}
