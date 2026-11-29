import Foundation

/// The week at a glance for the library: time per day, the streak and the books finished this year.
nonisolated struct StatsSummary: Equatable, Sendable {
    struct Day: Equatable, Sendable {
        var date: Date
        var seconds: Int
        var isToday: Bool
    }

    /// The seven days of this week, starting on the calendar's first weekday.
    var week: [Day] = []
    var weekSeconds = 0
    var streak = ReadingStreak()
    var year = 0
    var booksThisYear = 0
    /// 0 when no goal is set.
    var goal = 0

    var goalReached: Bool { ReadingGoal.isReached(books: booksThisYear, goal: goal) }
    var hasReadingThisWeek: Bool { weekSeconds > 0 }

    /// The day this week with the most time, the earliest on a tie.
    var busiestDay: Day? { week.earliestMax(by: \.seconds) }

    /// "8 of 20 books in 2026", or the count alone without a goal.
    var booksLine: String {
        let periodName = "in \(String(year))"
        if goalReached { return ReadingGoal.reachedText(goal: goal, periodName: periodName) }
        if goal > 0 { return "\(booksThisYear) of \(goal) books \(periodName)" }
        return "\(booksThisYear) \(booksThisYear == 1 ? "book" : "books") \(periodName)"
    }

    /// The whole card as one sentence for VoiceOver.
    var spokenDescription: String {
        var parts = ["This week", hasReadingThisWeek ? "\(ReadingDurationText.spoken(weekSeconds)) reading" : "no reading yet"]
        if let busiest = busiestDay {
            parts.append("most on \(busiest.date.formatted(.dateTime.weekday(.wide))), \(ReadingDurationText.spoken(busiest.seconds))")
        }
        if streak.current > 0 { parts.append("\(streak.current) day streak") }
        parts.append(booksLine)
        return parts.joined(separator: ", ")
    }

    static func make(days: [DayRecord], finishedAt: [Date], goal: Int, today: Date = .now, calendar: Calendar = .current) -> StatsSummary {
        var summary = StatsSummary(goal: goal)
        summary.year = calendar.component(.year, from: today)
        summary.booksThisYear = finishedAt.count { calendar.component(.year, from: $0) == summary.year }
        summary.streak = ReadingStreak.make(days: days.map(\.day), today: today, calendar: calendar)

        let todayStart = calendar.startOfDay(for: today)
        let weekStart = calendar.dateInterval(of: .weekOfYear, for: today)?.start ?? todayStart
        let secondsByDay = days.reduce(into: [Date: Int]()) { $0[calendar.startOfDay(for: $1.day), default: 0] += $1.seconds }
        summary.week = (0..<7).compactMap { offset in
            calendar.date(byAdding: .day, value: offset, to: weekStart).map {
                Day(date: $0, seconds: secondsByDay[$0] ?? 0, isToday: $0 == todayStart)
            }
        }
        summary.weekSeconds = summary.week.reduce(0) { $0 + $1.seconds }
        return summary
    }
}
