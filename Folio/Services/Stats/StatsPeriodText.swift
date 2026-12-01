import Foundation

/// How the stats name the period they show, worked out once per period.
nonisolated struct StatsPeriodText: Equatable, Sendable {
    var isYear = false
    var isThisYear = false
    /// "in 2026" or "all time", after "12 books finished".
    var name = ""
    var recapTitle = ""

    init() {}

    init(_ period: StatsPeriod, now: Date = .now, calendar: Calendar = .current) {
        switch period {
        case .year(let year):
            isYear = true
            isThisYear = year == calendar.component(.year, from: now)
            name = "in \(String(year))"
            recapTitle = "My reading \(name)"
        case .all:
            name = "all time"
            recapTitle = "My reading so far"
        }
    }

    /// The period's chip: "2026" or "All time".
    static func chipTitle(_ period: StatsPeriod) -> String {
        if case .year(let year) = period { String(year) } else { "All time" }
    }
}
