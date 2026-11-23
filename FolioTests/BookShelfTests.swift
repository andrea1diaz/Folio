import Foundation
import Testing

@testable import Folio

@MainActor
struct BookShelfTests {
    private func book(_ title: String, author: String = "Someone", status: ReadingStatus = .unread, daysAgo: Int = 0) -> Book {
        let book = Book(title: title, authors: [author])
        book.status = status
        book.addedAt = Calendar.current.date(byAdding: .day, value: -daysAgo, to: .now) ?? .now
        return book
    }

    @Test func theWholeLibraryShowsRowsAndSkipsEmptyOnes() {
        let books = [book("A", status: .reading), book("B"), book("C", status: .finished)]

        let shelves = BookShelf.make(from: books, section: .all, search: "")

        #expect(shelves.map(\.title) == ["Currently reading", "Recently added", "Finished"])
        #expect(shelves.allSatisfy { !$0.isGrid })
    }

    @Test func noFinishedBooksMeansNoFinishedRow() {
        let shelves = BookShelf.make(from: [book("A"), book("B", status: .reading)], section: .all, search: "")

        #expect(shelves.map(\.title) == ["Currently reading", "Recently added"])
    }

    @Test func recentlyAddedIsNewestFirstAndCapped() {
        let books = (0..<20).map { book("Book \($0)", daysAgo: $0) }

        let recent = BookShelf.make(from: books, section: .all, search: "").first { $0.id == "recent" }

        #expect(recent?.books.count == 12)
        #expect(recent?.books.first?.title == "Book 0")
    }

    @Test func aSectionShowsOnlyItsStatusAsAGrid() {
        let books = [book("A", status: .reading), book("B", status: .finished), book("C", status: .finished, daysAgo: 3)]

        let shelves = BookShelf.make(from: books, section: .finished, search: "")

        #expect(shelves.count == 1)
        #expect(shelves[0].isGrid)
        #expect(shelves[0].books.map(\.title) == ["B", "C"])
    }

    @Test func searchMatchesTitleOrAuthorAcrossSections() {
        let books = [book("Fourth Wing", author: "Rebecca Yarros"), book("Powerless", author: "Lauren Roberts", status: .reading)]

        #expect(BookShelf.make(from: books, section: .reading, search: "yarros").first?.books.map(\.title) == ["Fourth Wing"])
        #expect(BookShelf.make(from: books, section: .all, search: "power").first?.books.map(\.title) == ["Powerless"])
        #expect(BookShelf.make(from: books, section: .all, search: "zzz").isEmpty)
    }
}
