import Foundation
import SwiftData
import Testing

@testable import Folio

@MainActor
struct ReadingLogTests {
    private let container: ModelContainer

    init() throws {
        container = try AppModelContainer.make(inMemory: true)
    }

    private var context: ModelContext { container.mainContext }

    private func book(_ title: String = "A") -> Book {
        let book = Book(title: title)
        context.insert(book)
        return book
    }

    private func date(_ day: Int, month: Int = 11) -> Date {
        Calendar.current.date(from: DateComponents(year: 2026, month: month, day: day, hour: 12))!
    }

    @Test func startingTwiceKeepsOneOpenReadThrough() {
        let book = book()

        let first = ReadingLog.startIfNeeded(for: book, context: context, at: date(3))
        let second = ReadingLog.startIfNeeded(for: book, context: context, at: date(5))

        #expect(first === second)
        #expect(ReadingLog.sessions(for: book.id, context: context).count == 1)
        #expect(first.startedAt == date(3))
        #expect(first.isOpen)
    }

    @Test func finishingClosesTheOpenReadThrough() {
        let book = book()
        ReadingLog.startIfNeeded(for: book, context: context, at: date(3))

        let session = ReadingLog.finish(book, context: context, at: date(20))

        #expect(session.startedAt == date(3))
        #expect(session.finishedAt == date(20))
        #expect(ReadingLog.sessions(for: book.id, context: context).count == 1)
    }

    @Test func finishingByHandRecordsAFinishedReadWithoutAStart() {
        let book = book()

        let session = ReadingLog.finish(book, context: context, at: date(20))

        #expect(session.startedAt == nil)
        #expect(session.finishedAt == date(20))
        #expect(ReadingLog.latestFinished(for: book.id, context: context) === session)
    }

    @Test func ratingABookFinishedBeforeTheLogExistedRecordsAFinishedRead() {
        let book = book()

        let first = ReadingLog.latestFinishedOrRecord(for: book, context: context)
        let second = ReadingLog.latestFinishedOrRecord(for: book, context: context)

        #expect(first === second)
        #expect(first.startedAt == nil)
        #expect(!first.isOpen)
    }

    @Test func ratingIsKeptWithinOneToFiveAndTheReviewIsTrimmed() {
        let book = book()
        let session = ReadingLog.finish(book, context: context)

        ReadingLog.save(stars: 9, review: "  Loved it \n", in: session, context: context)
        #expect(session.stars == 5)
        #expect(session.review == "Loved it")

        ReadingLog.save(stars: 3.7, review: "", in: session, context: context)
        #expect(session.stars == 3.5)
        ReadingLog.save(stars: -2, review: "", in: session, context: context)
        #expect(session.stars == 0)
    }

    @Test func markingUnreadDropsOnlyTheOpenReadThrough() {
        let book = book()
        ReadingLog.startIfNeeded(for: book, context: context, at: date(1))
        ReadingLog.finish(book, context: context, at: date(10))
        ReadingLog.startIfNeeded(for: book, context: context, at: date(12))

        ReadingLog.dropOpenSession(for: book.id, context: context)

        let remaining = ReadingLog.sessions(for: book.id, context: context)
        #expect(remaining.count == 1)
        #expect(remaining.first?.finishedAt == date(10))
    }

    @Test func rereadingAFinishedBookStartsANewReadThroughShownFirst() {
        let book = book()
        ReadingLog.startIfNeeded(for: book, context: context, at: date(1))
        ReadingLog.finish(book, context: context, at: date(10))

        let reread = ReadingLog.startIfNeeded(for: book, context: context, at: date(15))

        let sessions = ReadingLog.sessions(for: book.id, context: context)
        #expect(sessions.count == 2)
        #expect(sessions.first === reread)
        #expect(ReadingLog.latestFinished(for: book.id, context: context)?.finishedAt == date(10))
    }

    @Test func finishedReadsAreListedNewestFirst() {
        let book = book()
        ReadingLog.startIfNeeded(for: book, context: context, at: date(1))
        ReadingLog.finish(book, context: context, at: date(5))
        ReadingLog.startIfNeeded(for: book, context: context, at: date(6))
        ReadingLog.finish(book, context: context, at: date(20))

        #expect(ReadingLog.sessions(for: book.id, context: context).map(\.finishedAt) == [date(20), date(5)])
    }

    @Test func otherBooksAreUntouched() throws {
        let mine = book("Mine")
        let theirs = book("Theirs")
        ReadingLog.startIfNeeded(for: theirs, context: context)

        ReadingLog.dropOpenSession(for: mine.id, context: context)
        try ReadingLog.deleteAll(for: mine.id, context: context)

        #expect(ReadingLog.sessions(for: theirs.id, context: context).count == 1)
    }

    @Test func daysCountCalendarDaysFromStartToFinish() {
        #expect(ReadingLog.days(from: date(3), to: date(3)) == 0)
        #expect(ReadingLog.days(from: date(3), to: date(20)) == 17)
        #expect(ReadingLog.days(from: date(1, month: 10), to: date(1, month: 11)) == 31)
    }

    @Test func daysSpanDaylightSavingChangesAndNeverGoNegative() {
        let calendar = Calendar(identifier: .gregorian)
        let before = calendar.date(from: DateComponents(timeZone: TimeZone(identifier: "Europe/Prague"), year: 2026, month: 10, day: 24, hour: 23))
        let after = calendar.date(from: DateComponents(timeZone: TimeZone(identifier: "Europe/Prague"), year: 2026, month: 10, day: 26, hour: 1))
        var prague = calendar
        prague.timeZone = TimeZone(identifier: "Europe/Prague")!

        #expect(ReadingLog.days(from: before, to: after, calendar: prague) == 2)
        #expect(ReadingLog.days(from: date(20), to: date(3)) == nil)
        #expect(ReadingLog.days(from: nil, to: date(3)) == nil)
    }
}
