import Foundation
import Testing

@testable import Folio

@MainActor
struct ReadingStreakTests {
    private var calendar: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "UTC")!
        return calendar
    }

    private let today = Date(timeIntervalSince1970: 1_795_000_000)

    private func daysAgo(_ days: Int) -> Date {
        calendar.date(byAdding: .day, value: -days, to: today)!
    }

    @Test func aRunEndingTodayCounts() {
        let streak = ReadingStreak.make(days: [daysAgo(0), daysAgo(1), daysAgo(2), daysAgo(5)], today: today, calendar: calendar)

        #expect(streak.current == 3)
        #expect(streak.longest == 3)
    }

    @Test func aRunEndingYesterdayIsStillAlive() {
        let streak = ReadingStreak.make(days: [daysAgo(1), daysAgo(2)], today: today, calendar: calendar)

        #expect(streak.current == 2)
    }

    @Test func aGapBreaksTheRunButKeepsTheLongest() {
        let days = [daysAgo(2), daysAgo(10), daysAgo(11), daysAgo(12), daysAgo(13)]

        let streak = ReadingStreak.make(days: days, today: today, calendar: calendar)

        #expect(streak.current == 0)
        #expect(streak.longest == 4)
    }

    @Test func twoSittingsOnOneDayAreOneDay() {
        let streak = ReadingStreak.make(days: [daysAgo(0), daysAgo(0).addingTimeInterval(-3600)], today: today, calendar: calendar)

        #expect(streak.current == 1)
        #expect(ReadingStreak.make(days: [], today: today, calendar: calendar) == ReadingStreak())
    }
}
