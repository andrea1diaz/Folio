import Foundation
import Testing

@testable import Folio

@MainActor
struct LibraryCategoryTests {
    private func book(_ status: ReadingStatus) -> Book {
        let book = Book(title: "Book")
        book.status = status
        return book
    }

    @Test func sectionsWithBooksComeFirstWithTheirCounts() {
        let books = [book(.reading), book(.reading), book(.finished)]

        let categories = LibraryCategory.make(books: books, facts: .empty)

        #expect(categories.map(\.kind) == [.section(.reading), .section(.finished)])
        #expect(categories.map(\.count) == [2, 1])
    }

    @Test func thenTheMostCommonMoodsAndTagsUpToTheLimit() {
        let first = book(.unread)
        let second = book(.unread)
        var facts = LibraryFacts()
        facts.traits = [
            first.id: LibraryFacts.Traits(tags: ["fantasy", "romance"], moods: ["dark"]),
            second.id: LibraryFacts.Traits(tags: ["fantasy"], moods: ["dark", "funny"]),
        ]
        facts.moodOptions = ["dark", "funny"]
        facts.tagOptions = ["fantasy", "romance", "sci-fi"]

        let categories = LibraryCategory.make(books: [first, second], facts: facts, traitLimit: 3)

        #expect(categories.map(\.kind) == [.section(.unread), .mood("dark"), .mood("funny"), .tag("fantasy")])
        #expect(categories.map(\.count) == [2, 2, 1, 2])
        #expect(categories[1].title == "Dark")
    }

    @Test func traitsOfBooksNoLongerInTheLibraryAreNotCounted() {
        var facts = LibraryFacts()
        facts.traits = [UUID(): LibraryFacts.Traits(tags: ["fantasy"])]
        facts.tagOptions = ["fantasy"]

        #expect(LibraryCategory.make(books: [], facts: facts).isEmpty)
    }
}
