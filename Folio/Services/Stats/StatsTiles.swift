import Foundation

/// One stat tile's words.
nonisolated struct StatTileContent: Equatable, Sendable, Identifiable {
    var title: String
    var value: String
    var detail: String
    /// The value as VoiceOver should say it, when the screen shortens it.
    var spokenValue: String?

    var id: String { title }
}

/// The words of the stats screen's tiles, built once per period rather than on every redraw.
nonisolated enum StatsTiles {
    /// Time reading, pages an hour, pages read and the streak.
    static func time(_ stats: ReadingStats, streak: ReadingStreak) -> [StatTileContent] {
        let reading = stats.reading
        return [
            StatTileContent(
                title: "Time reading", value: reading.seconds == 0 ? "None yet" : ReadingDurationText.short(reading.seconds),
                detail: stats.readingDays == 0
                    ? "Counted while a book is open" : "\(ReadingDurationText.short(reading.seconds / stats.readingDays)) a reading day",
                spokenValue: reading.seconds == 0 ? nil : ReadingDurationText.spoken(reading.seconds)),
            StatTileContent(
                title: "Pages an hour", value: reading.pagesPerHour.map { "\(Int($0.rounded()))" } ?? "None yet",
                detail: reading.pagesPerHour.map { ReadingDurationText.perPage($0) } ?? "Read \(BookPace.minimumPagesForPace) pages to see it"),
            StatTileContent(
                title: "Pages read", value: reading.pages == 0 ? "None yet" : "\(reading.pages)",
                detail: stats.readingDays == 0 ? "Pages turned forward" : "on \(dayCount(stats.readingDays))"),
            StatTileContent(
                title: "Streak", value: streak.current == 0 ? "None yet" : dayCount(streak.current),
                detail: streak.longest == 0 ? "Read today to start one" : "Longest \(dayCount(streak.longest))"),
        ]
    }

    /// Days per book, the average rating and the weekday with the most reading.
    static func reads(_ stats: ReadingStats, calendar: Calendar = .current) -> [StatTileContent] {
        [
            StatTileContent(
                title: "Days reading", value: stats.readsWithDays == 0 ? "None yet" : "\(stats.totalDays)",
                detail: stats.averageDays.map { "\($0.formatted(.number.precision(.fractionLength(0)))) per book on average" }
                    ?? "Older books have no start date"),
            StatTileContent(
                title: "Average rating", value: stats.averageRating.map { $0.formatted(.number.precision(.fractionLength(1))) } ?? "None yet",
                detail: stats.ratedCount == 0 ? "Rate a finished book" : "from \(stats.ratedCount) rated"),
            StatTileContent(
                title: "Favourite day", value: stats.favoriteWeekday.map { calendar.weekdaySymbols[$0.weekday - 1] } ?? "None yet",
                detail: stats.favoriteWeekday.map { "\(ReadingDurationText.short($0.seconds)) read in all" } ?? "Read on a few days to see it"),
        ]
    }

    private static func dayCount(_ count: Int) -> String {
        count == 1 ? "1 day" : "\(count) days"
    }
}
