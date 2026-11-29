import Foundation
import SwiftData
import Testing

@testable import Folio

@MainActor
struct BookActionsTests {
    private let container: ModelContainer
    private let storage = LibraryStorage(root: FileManager.default.temporaryDirectory.appendingPathComponent("BookActionsTests-\(UUID().uuidString)"))

    init() throws {
        container = try AppModelContainer.make(inMemory: true)
    }

    @Test func finishingABookMarksItFullyRead() {
        let context = container.mainContext
        let book = Book(title: "A")
        book.progress = 0.4
        context.insert(book)

        BookActions.setStatus(.finished, for: book, context: context)

        #expect(book.status == .finished)
        #expect(book.progress == 1)
    }

    @Test func markingUnreadStartsTheBookOver() {
        let context = container.mainContext
        let book = Book(title: "A")
        book.status = .reading
        book.progress = 0.4
        book.lastLocatorJSON = "{}"
        context.insert(book)

        BookActions.setStatus(.unread, for: book, context: context)

        #expect(book.status == .unread)
        #expect(book.progress == 0)
        #expect(book.lastLocatorJSON.isEmpty)
    }

    @Test func deletingABookRemovesItsRowAndFiles() throws {
        let context = container.mainContext
        defer { try? FileManager.default.removeItem(at: storage.root) }
        try storage.prepare()
        let book = Book(title: "A")
        book.fileName = "a.epub"
        book.coverFileName = "a.jpg"
        try Data([1]).write(to: storage.bookURL(fileName: "a.epub"))
        try Data([2]).write(to: #require(storage.coverURL(fileName: "a.jpg")))
        context.insert(book)
        context.saveOrLog()

        BookActions.delete(book, storage: storage, context: context)

        #expect(try context.fetch(FetchDescriptor<Book>()).isEmpty)
        #expect(!FileManager.default.fileExists(atPath: storage.bookURL(fileName: "a.epub").path))
        #expect(try !FileManager.default.fileExists(atPath: #require(storage.coverURL(fileName: "a.jpg")).path))
    }

    @Test func onlyEpubFilesAreImportedFromADrop() throws {
        let urls = try [
            #require(URL(string: "file:///tmp/Book.EPUB")), #require(URL(string: "file:///tmp/notes.txt")),
            #require(URL(string: "https://example.com/other.epub")),
        ]

        let epubs = ImportSession.epubFiles(in: urls)

        #expect(epubs.map(\.lastPathComponent) == ["Book.EPUB"])
    }

    @Test func deletingABookRemovesItsAnnotationsAndOnlyThose() throws {
        let context = container.mainContext
        let book = Book(title: "A")
        let other = Book(title: "B")
        context.insert(book)
        context.insert(other)
        context.insert(Highlight(bookID: book.id, locatorJSON: "{}", quote: "Q", chapterTitle: "", color: .blue, position: 0.1))
        context.insert(Bookmark(bookID: book.id, locatorJSON: "{}", chapterTitle: "", position: 0.1))
        context.insert(Highlight(bookID: other.id, locatorJSON: "{}", quote: "Keep", chapterTitle: "", color: .blue, position: 0.1))
        try context.save()

        BookActions.delete(book, storage: storage, context: context)

        let highlights = try context.fetch(FetchDescriptor<Highlight>())
        #expect(highlights.map(\.quote) == ["Keep"])
        #expect(try context.fetch(FetchDescriptor<Bookmark>()).isEmpty)
    }

    @Test func finishingABookClosesItsReadThroughOnce() {
        let context = container.mainContext
        let book = Book(title: "A")
        context.insert(book)
        ReadingLog.startIfNeeded(for: book, context: context)

        let session = BookActions.setStatus(.finished, for: book, context: context)
        let again = BookActions.setStatus(.finished, for: book, context: context)

        #expect(session?.finishedAt != nil)
        #expect(again == nil)
        #expect(ReadingLog.sessions(for: book.id, context: context).count == 1)
    }

    @Test func markingUnreadDropsTheOpenReadThroughButKeepsFinishedOnes() {
        let context = container.mainContext
        let book = Book(title: "A")
        context.insert(book)
        BookActions.setStatus(.finished, for: book, context: context)
        ReadingLog.startIfNeeded(for: book, context: context)

        BookActions.setStatus(.unread, for: book, context: context)

        let sessions = ReadingLog.sessions(for: book.id, context: context)
        #expect(sessions.count == 1)
        #expect(sessions.first?.isOpen == false)
    }

    @Test func deletingABookRemovesItsReadingLog() throws {
        let context = container.mainContext
        let book = Book(title: "A")
        let other = Book(title: "B")
        context.insert(book)
        context.insert(other)
        ReadingLog.startIfNeeded(for: book, context: context)
        ReadingLog.startIfNeeded(for: other, context: context)
        try context.save()

        BookActions.delete(book, storage: storage, context: context)

        #expect(try context.fetch(FetchDescriptor<ReadingSession>()).map(\.bookID) == [other.id])
    }

    @Test func changingStatusForSeveralBooksAppliesToEach() {
        let context = container.mainContext
        let books = (0..<3).map { Book(title: "Book \($0)") }
        books.forEach(context.insert)

        BookActions.setStatus(.finished, for: books, context: context)

        #expect(books.allSatisfy { $0.status == .finished && $0.progress == 1 })
    }

    @Test func deletingSeveralBooksRemovesAllOfThem() throws {
        let context = container.mainContext
        let books = (0..<3).map { Book(title: "Book \($0)") }
        books.forEach(context.insert)
        context.saveOrLog()

        let failed = BookActions.delete(books, storage: storage, context: context)

        #expect(failed == 0)
        #expect(try context.fetch(FetchDescriptor<Book>()).isEmpty)
    }

    @Test func renamingSavesTheTrimmedTitle() {
        let context = container.mainContext
        let book = Book(title: "Old")
        context.insert(book)

        BookActions.rename(book, to: "  New title \n", context: context)

        #expect(book.title == "New title")
    }

    @Test func aBlankTitleKeepsTheOldOne() {
        let context = container.mainContext
        let book = Book(title: "Old")
        context.insert(book)

        BookActions.rename(book, to: "   ", context: context)

        #expect(book.title == "Old")
    }
}
