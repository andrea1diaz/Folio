import Foundation

/// How many books the person wants to finish this year, kept in `@AppStorage`. 0 means no goal.
nonisolated enum ReadingGoal {
    static let storageKey = "readingGoal.books"
    static let range = 0...200

    static func isReached(books: Int, goal: Int) -> Bool {
        goal > 0 && books >= goal
    }

    /// "Goal of 20 reached in 2026".
    static func reachedText(goal: Int, periodName: String) -> String {
        "Goal of \(goal) reached \(periodName)"
    }

    /// How this year's count stands against an even pace toward the goal: ahead, on pace, or how many a month it needs
    /// from now. Nil without a goal or once it is reached.
    static func paceText(books: Int, goal: Int, on date: Date = .now, calendar: Calendar = .current) -> String? {
        guard goal > 0, books < goal, let year = calendar.dateInterval(of: .year, for: date) else { return nil }
        let ahead = Int((Double(books) - Double(goal) * date.timeIntervalSince(year.start) / year.duration).rounded())
        if ahead > 0 { return "\(ahead) \(ahead == 1 ? "book" : "books") ahead of pace" }
        if ahead == 0 { return "On pace" }
        let monthsLeft = 13 - calendar.component(.month, from: date)
        let perMonth = Int((Double(goal - books) / Double(monthsLeft)).rounded(.up))
        return "\(perMonth) \(perMonth == 1 ? "book" : "books") a month to reach \(goal)"
    }

    /// Steps of one up to 10 books, then of five, so a common goal like 20 is a few taps away.
    static func increased(_ goal: Int) -> Int {
        min(goal >= 10 ? goal + 5 - goal % 5 : goal + 1, range.upperBound)
    }

    static func decreased(_ goal: Int) -> Int {
        max(goal > 10 ? (goal - 1) / 5 * 5 : goal - 1, range.lowerBound)
    }
}
