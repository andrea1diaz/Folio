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
        let books = [book("A", status: .reading), book("B", daysAgo: 30), book("C", status: .finished, daysAgo: 40)]

        let shelves = BookShelf.make(from: books, section: .all, search: "")

        #expect(shelves.map(\.title) == ["Currently reading", "New", "Recently added", "Finished"])
        #expect(shelves.allSatisfy { !$0.isGrid })
    }

    @Test func noFinishedBooksMeansNoFinishedRow() {
        let shelves = BookShelf.make(from: [book("A"), book("B", status: .reading)], section: .all, search: "")

        #expect(shelves.map(\.title) == ["Currently reading", "New"])
    }

    @Test func recentlyAddedIsNewestFirstAndCapped() {
        let books = (0..<20).map { book("Book \($0)", daysAgo: $0 * 2) }

        let recent = BookShelf.make(from: books, section: .all, search: "").first { $0.id == "recent" }

        #expect(recent?.books.count == 12)
        #expect(recent?.books.first?.title == "Book 0")
    }

    @Test func aSectionShowsOnlyItsStatusAsAGrid() {
        let books = [book("A", status: .reading), book("B", status: .finished), book("C", status: .finished, daysAgo: 3)]

        let shelves = BookShelf.make(from: books, section: .finished, search: "")

        #expect(shelves.count == 1)
        #expect(shelves[0].isGrid)
        #expect(shelves[0].title == nil)
        #expect(shelves[0].count == 2)
        #expect(shelves[0].books.map(\.title) == ["B", "C"])
    }

    @Test func searchStaysInsideTheSelectedSection() {
        let books = [book("Fourth Wing", author: "Rebecca Yarros"), book("Powerless", author: "Lauren Roberts", status: .reading)]

        #expect(BookShelf.make(from: books, section: .reading, search: "yarros").isEmpty)
        #expect(BookShelf.make(from: books, section: .unread, search: "yarros").first?.books.map(\.title) == ["Fourth Wing"])
        #expect(BookShelf.make(from: books, section: .all, search: "power").first?.books.map(\.title) == ["Powerless"])
        #expect(BookShelf.make(from: books, section: .all, search: "zzz").isEmpty)
    }

    @Test func searchResultsAreTitledAndCounted() {
        let shelf = BookShelf.make(from: [book("Fourth Wing"), book("Fourth Wing 2")], section: .all, search: "fourth").first

        #expect(shelf?.title == "Results")
        #expect(shelf?.count == 2)
    }

    @Test func theReadingRowIsOrderedByLastOpened() {
        let first = book("First", status: .reading, daysAgo: 1)
        let second = book("Second", status: .reading, daysAgo: 5)
        let never = book("Never opened", status: .reading, daysAgo: 0)
        second.lastOpenedAt = .now
        first.lastOpenedAt = .now.addingTimeInterval(-3600)

        let row = BookShelf.make(from: [first, second, never], section: .all, search: "").first { $0.id == "reading" }

        #expect(row?.books.map(\.title) == ["Second", "First", "Never opened"])
    }

    @Test func theReadingSectionIsOrderedByLastOpened() {
        let older = book("Older", status: .reading, daysAgo: 0)
        let newer = book("Newer", status: .reading, daysAgo: 9)
        newer.lastOpenedAt = .now

        let shelf = BookShelf.make(from: [older, newer], section: .reading, search: "").first

        #expect(shelf?.books.map(\.title) == ["Newer", "Older"])
    }

    @Test func aFeaturedBookMovesTheOtherReadingBooksBesideIt() {
        let featured = book("Featured", status: .reading)
        let older = book("Older", status: .reading, daysAgo: 1)
        let newer = book("Newer", status: .reading, daysAgo: 2)
        newer.lastOpenedAt = .now
        let books = [featured, older, newer]

        let shelves = BookShelf.make(from: books, section: .all, search: "", featured: featured)

        #expect(shelves.first { $0.id == "reading" } == nil)
        #expect(BookShelf.alsoReading(from: books, featured: featured).map(\.title) == ["Newer", "Older"])
    }

    @Test func viewAllIsOfferedOnlyPastTheRowLimit() {
        let few = (0..<12).map { book("Book \($0)", daysAgo: $0) }
        let many = (0..<13).map { book("Book \($0)", daysAgo: $0) }

        #expect(BookShelf.make(from: few, section: .all, search: "").first { $0.id == "new" }?.hasMore == false)
        let new = BookShelf.make(from: many, section: .all, search: "").first { $0.id == "new" }
        #expect(new?.hasMore == true)
        #expect(new?.total == 13)
        #expect(new?.count == 12)
        #expect(new?.countLine == "Added in the last two weeks, 13 books")
    }

    @Test func newHoldsTheBooksAddedInTheLastTwoWeeks() {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "UTC") ?? .gmt
        let now = Date(timeIntervalSince1970: 1_800_000_000)
        let inside = Book(title: "Inside")
        inside.addedAt = now.addingTimeInterval(-14 * 86_400)
        let outside = Book(title: "Outside")
        outside.addedAt = now.addingTimeInterval(-14 * 86_400 - 60)

        let new = BookShelf.make(from: [inside, outside], section: .all, search: "", now: now, calendar: calendar).first { $0.id == "new" }

        #expect(new?.books.map(\.title) == ["Inside"])
    }

    @Test func recentlyAddedIsSkippedWhenNewAlreadyShowsItsBooks() {
        let books = (0..<5).map { book("Book \($0)", daysAgo: $0) }

        let shelves = BookShelf.make(from: books, section: .all, search: "")

        #expect(shelves.map(\.id) == ["new"])
    }

    @Test func aFocusedRowShowsWholeAsATitledGrid() {
        let books = (0..<20).map { book("Book \($0)", daysAgo: 20 + $0) }

        let shelves = BookShelf.make(from: books, section: .all, search: "", focus: "recent")

        #expect(shelves.count == 1)
        #expect(shelves[0].title == "Recently added")
        #expect(shelves[0].isGrid)
        #expect(shelves[0].count == 20)
        #expect(!shelves[0].hasMore)
    }

    @Test func aFocusedRowThatEmptiedOutGivesNoShelves() {
        let books = [book("Read", status: .finished, daysAgo: 30)]
        books[0].status = .unread

        #expect(BookShelf.make(from: books, section: .all, search: "", focus: "finished").isEmpty)
    }

    @Test func aSortTurnsTheLibraryIntoOneTitledGrid() {
        let books = [book("B"), book("A", status: .reading), book("C", status: .finished)]

        let shelves = BookShelf.make(from: books, section: .all, search: "", sort: .title)

        #expect(shelves.count == 1)
        #expect(shelves[0].title == "All books")
        #expect(shelves[0].isGrid)
        #expect(shelves[0].books.map(\.title) == ["A", "B", "C"])
    }

    @Test func sortsByAuthorThenTitle() {
        let books = [book("Z", author: "Adams"), book("A", author: "Adams"), book("M", author: "Baker")]

        let titles = BookShelf.make(from: books, section: .all, search: "", sort: .author).first?.books.map(\.title)

        #expect(titles == ["A", "Z", "M"])
    }

    @Test func sortsByRatingWithUnratedLast() {
        let low = book("Low", daysAgo: 1)
        let high = book("High", daysAgo: 2)
        let unrated = book("Unrated", daysAgo: 0)
        var facts = LibraryFacts()
        facts.ratings = [low.id: 2.5, high.id: 5]

        let titles = BookShelf.make(from: [unrated, low, high], section: .all, search: "", sort: .rating, facts: facts).first?.books.map(\.title)

        #expect(titles == ["High", "Low", "Unrated"])
    }

    @Test func sortsByDateAddedAndLastOpened() {
        let old = book("Old", daysAgo: 9)
        let new = book("New", daysAgo: 1)
        old.lastOpenedAt = .now

        #expect(BookShelf.make(from: [old, new], section: .all, search: "", sort: .added).first?.books.map(\.title) == ["New", "Old"])
        #expect(BookShelf.make(from: [new, old], section: .all, search: "", sort: .lastOpened).first?.books.map(\.title) == ["Old", "New"])
    }

    @Test func aFilterNarrowsByTagAndHidesWarnings() {
        let fantasy = book("Fantasy")
        let dark = book("Dark")
        let unknown = book("Unknown")
        var facts = LibraryFacts()
        facts.traits = [
            fantasy.id: LibraryFacts.Traits(tags: ["fantasy"], warnings: []),
            dark.id: LibraryFacts.Traits(tags: ["fantasy"], warnings: ["death"]),
        ]
        let books = [fantasy, dark, unknown]

        let byTag = LibraryFilter(tags: ["fantasy"])
        let byWarning = LibraryFilter(hiddenWarnings: ["death"])

        #expect(
            Set(BookShelf.make(from: books, section: .all, search: "", filter: byTag, facts: facts).first?.books.map(\.title) ?? []) == ["Fantasy", "Dark"])
        #expect(
            Set(BookShelf.make(from: books, section: .all, search: "", filter: byWarning, facts: facts).first?.books.map(\.title) ?? []) == [
                "Fantasy", "Unknown",
            ])
    }
}
