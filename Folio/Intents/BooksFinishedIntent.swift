import AppIntents
import Foundation
import SwiftData

struct BooksFinishedIntent: AppIntent {
    static let title: LocalizedStringResource = "Books Finished This Year"
    static let description = IntentDescription("Tells how many books you've finished this year and how your yearly goal stands.")
    static let openAppWhenRun = false

    @MainActor
    func perform() async throws -> some IntentResult & ProvidesDialog {
        let year = Calendar.current.component(.year, from: .now)
        let records = StatsLoader.records(context: AppModelContainer.shared.mainContext)
        let books = ReadingStats.make(records, period: .year(year)).booksFinished
        let goal = UserDefaults.standard.integer(forKey: ReadingGoal.storageKey)
        return .result(dialog: "\(Self.dialog(books: books, goal: goal, year: year))")
    }

    nonisolated static func dialog(books: Int, goal: Int, year: Int) -> String {
        let count = books == 1 ? "1 book" : "\(books) books"
        if books == 0 {
            return goal > 0 ? "You haven't finished a book in \(year) yet. Your goal is \(goal)." : "You haven't finished a book in \(year) yet."
        }
        if ReadingGoal.isReached(books: books, goal: goal) { return "You've finished \(count) in \(year) and reached your goal of \(goal)." }
        if goal > 0 { return "You've finished \(count) in \(year), \(goal - books) to go for your goal of \(goal)." }
        return "You've finished \(count) in \(year)."
    }
}
