import Foundation
import SwiftData
import Testing

@testable import Folio

@MainActor
struct BookDataStoreTests {
    private let container: ModelContainer

    init() throws {
        container = try AppModelContainer.make(inMemory: true)
    }

    private var context: ModelContext { container.mainContext }

    private func data(_ source: BookDataSource = .fable, score: Double = 4) -> FetchedBookData {
        FetchedBookData(sourceURL: "https://example.com", score: score, tags: ["Fantasy"])
    }

    @Test func storingKeepsOneSnapshotPerSourceInSourceOrder() {
        let bookID = UUID()
        BookDataStore.store([.hardcover: .found(data(.hardcover)), .fable: .found(data(.fable))], for: bookID, context: context)
        BookDataStore.store([.fable: .found(data(.fable, score: 3))], for: bookID, context: context)

        let snapshots = BookDataStore.snapshots(for: bookID, context: context)

        #expect(snapshots.map(\.source) == [.fable, .hardcover])
        #expect(snapshots.first?.score == 3)
    }

    @Test func aSourceWithNothingIsKeptAsNotFoundWithItsDate() {
        let bookID = UUID()
        let day = Date(timeIntervalSince1970: 1_700_000_000)

        BookDataStore.store([.hardcover: .notFound], for: bookID, context: context, at: day)

        let snapshot = BookDataStore.snapshots(for: bookID, context: context).first
        #expect(snapshot?.isFound == false)
        #expect(snapshot?.fetchedAt == day)
    }

    @Test func aSourceThatFailedKeepsWhatItHad() {
        let bookID = UUID()
        BookDataStore.store([.fable: .found(data(.fable))], for: bookID, context: context)

        BookDataStore.store([.fable: .failed, .hardcover: .tokenRejected], for: bookID, context: context)

        let snapshots = BookDataStore.snapshots(for: bookID, context: context)
        #expect(snapshots.map(\.source) == [.fable])
        #expect(snapshots.first?.isFound == true)
    }

    @Test func snapshotsOfOtherBooksAreLeftAlone() throws {
        let first = UUID()
        let second = UUID()
        BookDataStore.store([.fable: .found(data(.fable))], for: first, context: context)
        BookDataStore.store([.fable: .found(data(.fable))], for: second, context: context)

        try BookDataStore.deleteAll(for: first, context: context)

        #expect(BookDataStore.snapshots(for: first, context: context).isEmpty)
        #expect(BookDataStore.snapshots(for: second, context: context).count == 1)
    }

    @Test func deletingABookRemovesItsBookData() throws {
        let book = Book(title: "A")
        context.insert(book)
        BookDataStore.store([.fable: .found(data(.fable))], for: book.id, context: context)
        let bookID = book.id

        BookActions.delete(
            book, storage: LibraryStorage(root: FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)), context: context)

        #expect(BookDataStore.snapshots(for: bookID, context: context).isEmpty)
    }

    @Test func rowsFromARemovedSourceAreHiddenAndClearedOnTheNextStore() throws {
        let bookID = UUID()
        let old = BookDataSnapshot(bookID: bookID, source: .fable, data: data())
        old.sourceRaw = "openLibrary"
        context.insert(old)

        #expect(BookDataStore.snapshots(for: bookID, context: context).isEmpty)

        BookDataStore.store([.fable: .found(data(.fable))], for: bookID, context: context)

        #expect(try context.fetch(FetchDescriptor<BookDataSnapshot>()).map(\.sourceRaw) == ["fable"])
    }
}
