import Testing

@testable import Folio

@MainActor
struct BooksFinishedIntentTests {
    @Test func dialogSaysTheCountAndHowTheGoalStands() {
        #expect(BooksFinishedIntent.dialog(books: 12, goal: 20, year: 2026) == "You've finished 12 books in 2026, 8 to go for your goal of 20.")
        #expect(BooksFinishedIntent.dialog(books: 20, goal: 20, year: 2026) == "You've finished 20 books in 2026 and reached your goal of 20.")
        #expect(BooksFinishedIntent.dialog(books: 1, goal: 0, year: 2026) == "You've finished 1 book in 2026.")
    }

    @Test func noBooksYetSaysSo() {
        #expect(BooksFinishedIntent.dialog(books: 0, goal: 0, year: 2026) == "You haven't finished a book in 2026 yet.")
        #expect(BooksFinishedIntent.dialog(books: 0, goal: 12, year: 2026) == "You haven't finished a book in 2026 yet. Your goal is 12.")
    }
}
