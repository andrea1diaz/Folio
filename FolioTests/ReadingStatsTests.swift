import Foundation
import SwiftData
import Testing

@testable import Folio

@MainActor
struct ReadingStatsTests {
    private var calendar: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "UTC")!
        return calendar
    }

    private func date(_ year: Int, _ month: Int, _ day: Int) -> Date {
        calendar.date(from: DateComponents(year: year, month: month, day: day, hour: 12))!
    }

    private func record(finished: Date, started: Date? = nil, rating: Double = 0, bookID: UUID = UUID()) -> ReadRecord {
        ReadRecord(bookID: bookID, startedAt: started, finishedAt: finished, rating: rating)
    }

    private var records: [ReadRecord] {
        [
            record(finished: date(2026, 3, 10), started: date(2026, 3, 1), rating: 4.5),
            record(finished: date(2026, 3, 20), started: date(2026, 3, 18), rating: 3),
            record(finished: date(2026, 12, 31), rating: 0),
            record(finished: date(2025, 1, 5), started: date(2024, 12, 20), rating: 5),
        ]
    }

    @Test func aYearCountsOnlyItsOwnReads() {
        let stats = ReadingStats.make(records, period: .year(2026), calendar: calendar)

        #expect(stats.booksFinished == 3)
        #expect(stats.buckets.count == 12)
        #expect(stats.buckets[2] == StatsBucket(value: 3, amount: 2))
        #expect(stats.buckets[11] == StatsBucket(value: 12, amount: 1))
        #expect(stats.buckets[0].amount == 0)
    }

    @Test func daysSkipReadsWhoseStartWasNotSeen() {
        let stats = ReadingStats.make(records, period: .year(2026), calendar: calendar)

        #expect(stats.totalDays == 11)
        #expect(stats.readsWithDays == 2)
        #expect(stats.averageDays == 5.5)
    }

    @Test func unratedReadsAreLeftOutOfTheAverageAndSpread() {
        let stats = ReadingStats.make(records, period: .year(2026), calendar: calendar)

        #expect(stats.ratedCount == 2)
        #expect(stats.averageRating == 3.75)
        #expect(stats.ratingSpread[8] == 1)
        #expect(stats.ratingSpread[5] == 1)
        #expect(stats.ratingSpread.reduce(0, +) == 2)
    }

    @Test func allTimeGroupsByYearAndFillsTheGaps() {
        let spread = records + [record(finished: date(2023, 6, 1))]

        let stats = ReadingStats.make(spread, period: .all, calendar: calendar)

        #expect(stats.booksFinished == 5)
        #expect(stats.buckets.map(\.value) == [2023, 2024, 2025, 2026])
        #expect(stats.buckets.map(\.amount) == [1, 0, 1, 3])
    }

    @Test func theBusiestBucketIsTheEarliestOfTheTop() {
        let stats = ReadingStats.make(records, period: .year(2026), calendar: calendar)

        #expect(stats.busiestBucket == StatsBucket(value: 3, amount: 2))
        #expect(ReadingStats.make([], period: .year(2026), calendar: calendar).busiestBucket == nil)
    }

    @Test func yearsAreListedNewestFirst() {
        #expect(ReadingStats.years(in: records, calendar: calendar) == [2026, 2025])
        #expect(ReadingStats.years(in: [], calendar: calendar).isEmpty)
    }

    @Test func noReadsGiveEmptyStats() {
        let stats = ReadingStats.make([], period: .all, calendar: calendar)

        #expect(stats.booksFinished == 0)
        #expect(stats.averageRating == nil)
        #expect(stats.averageDays == nil)
        #expect(stats.buckets.isEmpty)
    }

    @Test func theLoaderReadsOnlyFinishedSessions() throws {
        let container = try AppModelContainer.make(inMemory: true)
        let context = container.mainContext
        context.insert(ReadingSession(bookID: UUID(), startedAt: date(2026, 1, 1)))
        let bookID = UUID()
        context.insert(ReadingSession(bookID: bookID, startedAt: date(2026, 1, 1), finishedAt: date(2026, 1, 9), stars: 4))

        let loaded = StatsLoader.records(context: context)

        #expect(loaded == [ReadRecord(bookID: bookID, startedAt: date(2026, 1, 1), finishedAt: date(2026, 1, 9), rating: 4)])
    }

    @Test func timeAndPagesCountOnlyTheirPeriod() {
        let bookID = UUID()
        let days = [
            DayRecord(bookID: bookID, day: date(2026, 2, 1), seconds: 1800, pages: 20, progress: 0.05),
            DayRecord(bookID: bookID, day: date(2026, 2, 2), seconds: 1800, pages: 25, progress: 0.06),
            DayRecord(bookID: bookID, day: date(2026, 7, 4), seconds: 600, pages: 5, progress: 0.01),
            DayRecord(bookID: bookID, day: date(2025, 7, 4), seconds: 3600, pages: 40, progress: 0.1),
        ]

        let stats = ReadingStats.make(records, days: days, period: .year(2026), calendar: calendar)

        #expect(stats.reading.seconds == 4200)
        #expect(stats.reading.pages == 50)
        #expect(stats.readingDays == 3)
        #expect(stats.books.map(\.bookID) == [bookID])
        #expect(stats.books.first?.pace.seconds == 4200)
        #expect(stats.timeBuckets[1] == StatsBucket(value: 2, amount: 3600))
        #expect(stats.timeBuckets[6] == StatsBucket(value: 7, amount: 600))
        #expect(ReadingStats.make(records, days: days, period: .all, calendar: calendar).reading.seconds == 7800)
    }

    @Test func booksAreOrderedByTimeSpent() {
        let quick = UUID()
        let slow = UUID()
        let days = [
            DayRecord(bookID: quick, day: date(2026, 2, 1), seconds: 600, pages: 10, progress: 0.05),
            DayRecord(bookID: slow, day: date(2026, 2, 1), seconds: 1800, pages: 10, progress: 0.05),
            DayRecord(bookID: slow, day: date(2026, 2, 2), seconds: 1800, pages: 10, progress: 0.05),
        ]

        let stats = ReadingStats.make([], days: days, period: .year(2026), calendar: calendar)

        #expect(stats.books.map(\.bookID) == [slow, quick])
        #expect(stats.books.first?.pace.pages == 20)
    }

    @Test func theBusiestTimeIsTheEarliestOfTheTop() {
        let days = [
            DayRecord(bookID: UUID(), day: date(2026, 3, 1), seconds: 600, pages: 1, progress: 0),
            DayRecord(bookID: UUID(), day: date(2026, 5, 1), seconds: 600, pages: 1, progress: 0),
            DayRecord(bookID: UUID(), day: date(2026, 1, 1), seconds: 60, pages: 1, progress: 0),
        ]

        let stats = ReadingStats.make([], days: days, period: .year(2026), calendar: calendar)

        #expect(stats.busiestTimeBucket == StatsBucket(value: 3, amount: 600))
        #expect(ReadingStats.make([], period: .year(2026), calendar: calendar).busiestTimeBucket == nil)
    }

    @Test func aYearWithOnlyReadingTimeIsListed() {
        let days = [DayRecord(bookID: UUID(), day: date(2027, 1, 2), seconds: 60, pages: 1, progress: 0)]

        #expect(ReadingStats.years(in: records, days: days, calendar: calendar) == [2027, 2026, 2025])
    }

    @Test func aBookReadTwiceInThePeriodCountsOnceAmongFinishedBooks() {
        let bookID = UUID()
        let reads = [record(finished: date(2026, 2, 1), bookID: bookID), record(finished: date(2026, 9, 1), bookID: bookID)]

        let stats = ReadingStats.make(reads, period: .year(2026), calendar: calendar)

        #expect(stats.booksFinished == 2)
        #expect(stats.finishedBookIDs == [bookID])
    }

    @Test func theFavouriteWeekdayHasTheMostTimeAndTiesGoToTheFirstOfTheWeek() {
        let bookID = UUID()
        // 2026-02-01 is a Sunday, 2026-02-02 a Monday.
        let tied = [
            DayRecord(bookID: bookID, day: date(2026, 2, 2), seconds: 600, pages: 5, progress: 0.01),
            DayRecord(bookID: bookID, day: date(2026, 2, 1), seconds: 600, pages: 5, progress: 0.01),
        ]
        let mondays = tied + [DayRecord(bookID: bookID, day: date(2026, 2, 9), seconds: 300, pages: 3, progress: 0.01)]

        #expect(ReadingStats.make([], days: tied, period: .all, calendar: calendar).favoriteWeekday == FavoriteWeekday(weekday: 1, seconds: 600))
        #expect(ReadingStats.make([], days: mondays, period: .all, calendar: calendar).favoriteWeekday == FavoriteWeekday(weekday: 2, seconds: 900))
        #expect(ReadingStats.make([], period: .all, calendar: calendar).favoriteWeekday == nil)
    }
}
