import Foundation

/// One finished read-through, as plain values.
nonisolated struct ReadRecord: Equatable, Sendable {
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

/// How many books were finished in a month, or in a year when all time is shown.
nonisolated struct StatsBucket: Equatable, Sendable {
    var value: Int
    var count: Int
}

/// What the stats screen shows, counted from finished reads.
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

    var averageDays: Double? { readsWithDays == 0 ? nil : Double(totalDays) / Double(readsWithDays) }
    var averageRating: Double? { ratedCount == 0 ? nil : ratingTotal / Double(ratedCount) }

    /// The month (or year) with the most finished books, the earliest on a tie, nil when none was finished.
    var busiestBucket: StatsBucket? {
        buckets.filter { $0.count > 0 }.max { $0.count < $1.count }.flatMap { best in buckets.first { $0.count == best.count } }
    }

    static func make(_ records: [ReadRecord], period: StatsPeriod, calendar: Calendar = .current) -> ReadingStats {
        let counted = records.filter { period.includes($0.finishedAt, calendar: calendar) }
        var stats = ReadingStats(booksFinished: counted.count)
        for record in counted {
            if let days = ReadingLog.days(from: record.startedAt, to: record.finishedAt, calendar: calendar) {
                stats.totalDays += days
                stats.readsWithDays += 1
            }
            if record.rating > 0 {
                stats.ratedCount += 1
                stats.ratingTotal += record.rating
                let step = min(max(Int((record.rating * 2).rounded()), 1), ratingSteps)
                stats.ratingSpread[step - 1] += 1
            }
        }
        stats.buckets = buckets(for: counted, period: period, calendar: calendar)
        return stats
    }

    /// The years that have a finished read, newest first.
    static func years(in records: [ReadRecord], calendar: Calendar = .current) -> [Int] {
        Set(records.map { calendar.component(.year, from: $0.finishedAt) }).sorted(by: >)
    }

    private static func buckets(for records: [ReadRecord], period: StatsPeriod, calendar: Calendar) -> [StatsBucket] {
        switch period {
        case .year:
            let counts = Dictionary(grouping: records) { calendar.component(.month, from: $0.finishedAt) }.mapValues(\.count)
            return (1...12).map { StatsBucket(value: $0, count: counts[$0] ?? 0) }
        case .all:
            let counts = Dictionary(grouping: records) { calendar.component(.year, from: $0.finishedAt) }.mapValues(\.count)
            guard let first = counts.keys.min(), let last = counts.keys.max() else { return [] }
            return (first...last).map { StatsBucket(value: $0, count: counts[$0] ?? 0) }
        }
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
