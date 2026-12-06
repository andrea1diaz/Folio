import Foundation

/// One finished read-through, as plain values.
nonisolated struct ReadRecord: Equatable, Sendable {
    var bookID: UUID
    var startedAt: Date?
    var finishedAt: Date
    /// In stars, 0 when the person didn't rate it.
    var rating: Double
}

/// Which finished reads the stats count.
nonisolated enum StatsPeriod: Hashable, Sendable {
    case all
    case year(Int)
}

/// The day of the week with the most time read, as the calendar numbers it (1 is Sunday).
nonisolated struct FavoriteWeekday: Equatable, Sendable {
    var weekday: Int
    var seconds: Int
}

/// How many books were finished, or seconds read, in a month, or in a year when all time is shown.
nonisolated struct StatsBucket: Equatable, Sendable {
    var value: Int
    var amount: Int
}

/// What the stats screen shows, counted from finished reads and the days spent reading.
nonisolated struct ReadingStats: Equatable, Sendable {
    static let ratingSteps = 10

    var booksFinished = 0
    /// Days spent on the reads whose start was seen, and how many reads that is.
    var totalDays = 0
    var readsWithDays = 0
    var ratedCount = 0
    var ratingTotal = 0.0
    /// Months 1 to 12 for a year, one entry per year from the first to the last for all time.
    var buckets: [StatsBucket] = []
    /// How many reads got 0.5, 1, 1.5 ... 5 stars.
    var ratingSpread = [Int](repeating: 0, count: ratingSteps)
    /// Time and pages read in the period.
    var reading = BookPace([])
    /// Days with some reading in the period.
    var readingDays = 0
    /// Each book read in the period, the most time first.
    var books: [BookTime] = []
    /// Seconds read, bucketed like `buckets`.
    var timeBuckets: [StatsBucket] = []
    /// The books finished in the period, each once.
    var finishedBookIDs: Set<UUID> = []
    var favoriteWeekday: FavoriteWeekday?

    var averageDays: Double? { readsWithDays == 0 ? nil : Double(totalDays) / Double(readsWithDays) }
    var averageRating: Double? { ratedCount == 0 ? nil : ratingTotal / Double(ratedCount) }

    /// The month (or year) with the most finished books, the earliest on a tie, nil when none was finished.
    var busiestBucket: StatsBucket? { buckets.earliestMax(by: \.amount) }
    /// The month (or year) with the most time read, the earliest on a tie.
    var busiestTimeBucket: StatsBucket? { timeBuckets.earliestMax(by: \.amount) }

    static func make(_ records: [ReadRecord], days: [DayRecord] = [], period: StatsPeriod, calendar: Calendar = .current) -> ReadingStats {
        let counted = records.filter { period.includes($0.finishedAt, calendar: calendar) }
        let countedDays = days.filter { period.includes($0.day, calendar: calendar) }
        var stats = ReadingStats(booksFinished: counted.count)
        for record in counted {
            if let spanDays = ReadingLog.days(from: record.startedAt, to: record.finishedAt, calendar: calendar) {
                stats.totalDays += spanDays
                stats.readsWithDays += 1
            }
            if record.rating > 0 {
                stats.ratedCount += 1
                stats.ratingTotal += record.rating
                let step = min(max(Int((record.rating * 2).rounded()), 1), ratingSteps)
                stats.ratingSpread[step - 1] += 1
            }
        }
        stats.buckets = buckets(for: counted.map { ($0.finishedAt, 1) }, period: period, calendar: calendar)
        stats.reading = BookPace(countedDays)
        stats.readingDays = Set(countedDays.map { calendar.startOfDay(for: $0.day) }).count
        stats.books = Dictionary(grouping: countedDays, by: \.bookID)
            .map { BookTime(bookID: $0.key, pace: BookPace($0.value)) }
            .sorted { $0.pace.seconds > $1.pace.seconds }
        stats.timeBuckets = buckets(for: countedDays.map { ($0.day, $0.seconds) }, period: period, calendar: calendar)
        stats.finishedBookIDs = Set(counted.map(\.bookID))
        stats.favoriteWeekday = favoriteWeekday(countedDays, calendar: calendar)
        return stats
    }

    /// The years that have a finished read or time spent reading, newest first.
    static func years(in records: [ReadRecord], days: [DayRecord] = [], calendar: Calendar = .current) -> [Int] {
        Set(records.map { calendar.component(.year, from: $0.finishedAt) } + days.map { calendar.component(.year, from: $0.day) })
            .sorted(by: >)
    }

    /// The weekday with the most seconds, the first in the calendar's week on a tie, nil when no time was read.
    private static func favoriteWeekday(_ days: [DayRecord], calendar: Calendar) -> FavoriteWeekday? {
        let seconds = sums(days.map { ($0.day, $0.seconds) }) { calendar.component(.weekday, from: $0) }
        let week = (0..<7).map { (calendar.firstWeekday - 1 + $0) % 7 + 1 }
        return week.map { FavoriteWeekday(weekday: $0, seconds: seconds[$0] ?? 0) }.earliestMax(by: \.seconds)
    }

    /// Adds up each amount into its month for a year, or its year for all time.
    private static func buckets(for amounts: [(date: Date, amount: Int)], period: StatsPeriod, calendar: Calendar) -> [StatsBucket] {
        switch period {
        case .year:
            let counts = sums(amounts) { calendar.component(.month, from: $0) }
            return (1...12).map { StatsBucket(value: $0, amount: counts[$0] ?? 0) }
        case .all:
            let counts = sums(amounts) { calendar.component(.year, from: $0) }
            guard let first = counts.keys.min(), let last = counts.keys.max() else { return [] }
            return (first...last).map { StatsBucket(value: $0, amount: counts[$0] ?? 0) }
        }
    }

    private static func sums(_ amounts: [(date: Date, amount: Int)], key: (Date) -> Int) -> [Int: Int] {
        amounts.reduce(into: [:]) { $0[key($1.date), default: 0] += $1.amount }
    }
}

nonisolated extension StatsPeriod {
    fileprivate func includes(_ date: Date, calendar: Calendar) -> Bool {
        switch self {
        case .all: true
        case .year(let year): calendar.component(.year, from: date) == year
        }
    }
}
