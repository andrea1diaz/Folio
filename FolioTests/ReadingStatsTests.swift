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

    private func record(finished: Date, started: Date? = nil, rating: Double = 0) -> ReadRecord {
        ReadRecord(startedAt: started, finishedAt: finished, rating: rating)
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
        #expect(stats.buckets[2] == StatsBucket(value: 3, count: 2))
        #expect(stats.buckets[11] == StatsBucket(value: 12, count: 1))
        #expect(stats.buckets[0].count == 0)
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
        #expect(stats.buckets.map(\.count) == [1, 0, 1, 3])
    }

    @Test func theBusiestBucketIsTheEarliestOfTheTop() {
        let stats = ReadingStats.make(records, period: .year(2026), calendar: calendar)

        #expect(stats.busiestBucket == StatsBucket(value: 3, count: 2))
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
        context.insert(ReadingSession(bookID: UUID(), startedAt: date(2026, 1, 1), finishedAt: date(2026, 1, 9), stars: 4))

        let loaded = StatsLoader.records(context: context)

        #expect(loaded == [ReadRecord(startedAt: date(2026, 1, 1), finishedAt: date(2026, 1, 9), rating: 4)])
    }
}
