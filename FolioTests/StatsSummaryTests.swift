import Foundation
import Testing

@testable import Folio

@MainActor
struct StatsSummaryTests {
    private var calendar: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "UTC")!
        calendar.firstWeekday = 2
        return calendar
    }

    /// Thursday, 26 November 2026.
    private var today: Date {
        calendar.date(from: DateComponents(year: 2026, month: 11, day: 26, hour: 20))!
    }

    private func day(_ dayOfMonth: Int, month: Int = 11, year: Int = 2026) -> Date {
        calendar.date(from: DateComponents(year: year, month: month, day: dayOfMonth))!
    }

    private func record(_ date: Date, minutes: Int) -> DayRecord {
        DayRecord(bookID: UUID(), day: date, seconds: minutes * 60, pages: minutes, progress: 0)
    }

    @Test func theWeekStartsOnTheFirstWeekdayAndAddsUpEachDay() {
        let days = [record(day(23), minutes: 20), record(day(26), minutes: 30), record(day(26), minutes: 15), record(day(22), minutes: 90)]

        let summary = StatsSummary.make(days: days, finishedAt: [], goal: 0, today: today, calendar: calendar)

        #expect(summary.week.count == 7)
        #expect(summary.week.first?.date == day(23))
        #expect(summary.week[3].seconds == 45 * 60)
        #expect(summary.week[3].isToday)
        #expect(summary.week.count(where: \.isToday) == 1)
        #expect(summary.weekSeconds == 65 * 60)
        #expect(summary.hasReadingThisWeek)
        #expect(!StatsSummary.make(days: [record(day(10), minutes: 30)], finishedAt: [], goal: 0, today: today, calendar: calendar).hasReadingThisWeek)
        #expect(summary.busiestDay?.date == day(26))
    }

    @Test func booksAndGoalCountOnlyThisYear() {
        let finished = [day(3, month: 1), day(10, month: 6), day(20, month: 12, year: 2025)]

        let summary = StatsSummary.make(days: [], finishedAt: finished, goal: 2, today: today, calendar: calendar)

        #expect(summary.year == 2026)
        #expect(summary.booksThisYear == 2)
        #expect(summary.goalReached)
        #expect(summary.booksLine == "Goal of 2 reached in 2026")
        #expect(!summary.hasReadingThisWeek)
        #expect(StatsSummary.make(days: [], finishedAt: finished, goal: 5, today: today, calendar: calendar).booksLine == "2 of 5 books in 2026")
        #expect(StatsSummary.make(days: [], finishedAt: finished, goal: 0, today: today, calendar: calendar).booksLine == "2 books in 2026")
    }

    @Test func theStreakComesFromTheDaysRead() {
        let days = [record(day(24), minutes: 5), record(day(25), minutes: 5), record(day(26), minutes: 5)]

        #expect(StatsSummary.make(days: days, finishedAt: [], goal: 0, today: today, calendar: calendar).streak.current == 3)
    }
}
