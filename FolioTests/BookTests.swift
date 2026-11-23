import Foundation
import SwiftData
import Testing

@testable import Folio

@MainActor
struct BookTests {
    @Test func aNewBookIsUnreadWithNoProgress() {
        let book = Book(title: "Powerless")

        #expect(book.status == .unread)
        #expect(book.progress == 0)
        #expect(book.lastLocatorJSON.isEmpty)
    }

    @Test func statusRoundTripsThroughItsStoredValue() {
        let book = Book(title: "Powerless")

        book.status = .finished

        #expect(book.statusRaw == "finished")
        book.statusRaw = "something else"
        #expect(book.status == .unread)
    }

    @Test func booksSaveAndFetchBack() throws {
        let container = try AppModelContainer.make(inMemory: true)
        let context = container.mainContext
        context.insert(Book(title: "Fourth Wing", authors: ["Rebecca Yarros"], isbn: "9781649374042"))
        context.saveOrLog()

        let books = try context.fetch(FetchDescriptor<Book>())

        #expect(books.map(\.title) == ["Fourth Wing"])
        #expect(books.first?.authors == ["Rebecca Yarros"])
    }

    @Test func aNameListedTwiceShowsOnce() {
        let book = Book(title: "The Secret Dinner", authors: ["Raphael Montes", "Raphael Montes", "Translator"])

        #expect(book.authorLine == "Raphael Montes, Translator")
    }
}
