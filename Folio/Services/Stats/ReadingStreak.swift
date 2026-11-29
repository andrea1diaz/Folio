import Foundation

/// Days in a row with some reading: the run going now and the longest one.
nonisolated struct ReadingStreak: Equatable, Sendable {
    var current = 0
    var longest = 0

    /// A run stays alive through today until the day is over, so a streak that ended yesterday still counts.
    static func make(days: [Date], today: Date = .now, calendar: Calendar = .current) -> ReadingStreak {
        let read = Set(days.map { calendar.startOfDay(for: $0) })
        guard !read.isEmpty else { return ReadingStreak() }

        var streak = ReadingStreak()
        var day = calendar.startOfDay(for: today)
        if !read.contains(day), let yesterday = calendar.date(byAdding: .day, value: -1, to: day) { day = yesterday }
        while read.contains(day), let before = calendar.date(byAdding: .day, value: -1, to: day) {
            streak.current += 1
            day = before
        }

        var run = 0
        var previous: Date?
        for day in read.sorted() {
            let follows = previous.flatMap { calendar.date(byAdding: .day, value: 1, to: $0) } == day
            run = follows ? run + 1 : 1
            streak.longest = max(streak.longest, run)
            previous = day
        }
        return streak
    }
}
