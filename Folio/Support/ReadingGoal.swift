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

    /// Steps of one up to 10 books, then of five, so a common goal like 20 is a few taps away.
    static func increased(_ goal: Int) -> Int {
        min(goal >= 10 ? goal + 5 - goal % 5 : goal + 1, range.upperBound)
    }

    static func decreased(_ goal: Int) -> Int {
        max(goal > 10 ? (goal - 1) / 5 * 5 : goal - 1, range.lowerBound)
    }
}
