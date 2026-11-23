import Foundation
import SwiftData
import Testing

@testable import Folio

@MainActor
struct ProgressSaverTests {
    private let container: ModelContainer

    init() throws {
        container = try AppModelContainer.make(inMemory: true)
    }

    @Test func theFirstSavedProgressStartsAReadThroughOnlyOnce() {
        let context = container.mainContext
        let book = Book(title: "A")
        context.insert(book)
        let saver = ProgressSaver(book: book, context: context)

        saver.record(locatorJSON: "{}", progress: 0.1)
        saver.flush()
        saver.record(locatorJSON: "{}", progress: 0.2)
        saver.flush()

        #expect(book.status == .reading)
        #expect(book.progress == 0.2)
        #expect(ReadingLog.sessions(for: book.id, context: context).count == 1)
    }

    @Test func aFinishedBookReadAgainStartsNoReadThrough() {
        let context = container.mainContext
        let book = Book(title: "A")
        context.insert(book)
        BookActions.setStatus(.finished, for: book, context: context)
        let saver = ProgressSaver(book: book, context: context)

        saver.record(locatorJSON: "{}", progress: 0.3)
        saver.flush()

        #expect(book.status == .finished)
        #expect(ReadingLog.sessions(for: book.id, context: context).filter(\.isOpen).isEmpty)
    }
}
