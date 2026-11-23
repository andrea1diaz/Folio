import Foundation
import SwiftData
import Testing

@testable import Folio

@MainActor
struct BookLookupTests {
    private let container: ModelContainer

    init() throws {
        container = try AppModelContainer.make(inMemory: true)
    }

    private var context: ModelContext { container.mainContext }

    @discardableResult
    private func book(_ title: String, status: ReadingStatus = .unread, opened: Int? = nil, added: Int = 0) -> Book {
        let book = Book(title: title)
        book.status = status
        book.addedAt = Date(timeIntervalSince1970: Double(1_700_000_000 + added))
        book.lastOpenedAt = opened.map { Date(timeIntervalSince1970: Double(1_700_000_000 + $0)) }
        context.insert(book)
        return book
    }

    @Test func theCurrentBookIsTheUnfinishedOneOpenedMostRecently() {
        book("Old", status: .reading, opened: 10)
        book("Newest finished", status: .finished, opened: 99)
        let latest = book("Latest", status: .reading, opened: 50)
        book("Never opened", status: .unread)

        #expect(BookLookup.current(context: context)?.id == latest.id)
    }

    @Test func noCurrentBookWhenNothingUnfinishedWasOpened() {
        book("Done", status: .finished, opened: 5)
        book("Fresh", status: .unread)

        #expect(BookLookup.current(context: context) == nil)
    }

    @Test func booksAreFoundByTitleAndById() {
        let wing = book("Fourth Wing")
        book("Iron Flame")

        #expect(BookLookup.books(titled: "wing", context: context).map(\.id) == [wing.id])
        #expect(BookLookup.book(id: wing.id, context: context)?.title == "Fourth Wing")
        #expect(BookLookup.book(id: UUID(), context: context) == nil)
    }

    @Test func suggestionsStartWithTheMostRecentlyOpened() {
        book("Added late", added: 100)
        let opened = book("Opened", opened: 5, added: 1)

        #expect(BookLookup.recent(context: context).first?.id == opened.id)
    }

    @Test func theRouterHandsOverOneBook() {
        let id = UUID()
        AppRouter.shared.bookToOpen = id

        #expect(AppRouter.shared.bookToOpen == id)
        AppRouter.shared.bookToOpen = nil
    }
}
