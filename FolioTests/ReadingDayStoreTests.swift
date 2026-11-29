import Foundation
import SwiftData
import Testing

@testable import Folio

@MainActor
struct ReadingDayStoreTests {
    private let container: ModelContainer

    init() throws {
        container = try AppModelContainer.make(inMemory: true)
    }

    private func date(daysAgo: Int, hour: Int = 12) -> Date {
        let day = Calendar.current.date(byAdding: .day, value: -daysAgo, to: Calendar.current.startOfDay(for: .now))!
        return Calendar.current.date(byAdding: .hour, value: hour, to: day)!
    }

    @Test func twoSittingsOnOneDayAddUp() throws {
        let context = container.mainContext
        let bookID = UUID()

        ReadingDayStore.add(seconds: 600, pages: 10, progress: 0.02, bookID: bookID, on: date(daysAgo: 0, hour: 9), context: context)
        ReadingDayStore.add(seconds: 300, pages: 4, progress: 0.01, bookID: bookID, on: date(daysAgo: 0, hour: 21), context: context)

        let rows = try context.fetch(FetchDescriptor<ReadingDay>())
        #expect(rows.count == 1)
        #expect(rows.first?.seconds == 900)
        #expect(rows.first?.pages == 14)
    }

    @Test func aNewDayOrBookMakesANewRow() throws {
        let context = container.mainContext
        let bookID = UUID()

        ReadingDayStore.add(seconds: 60, pages: 1, progress: 0, bookID: bookID, on: date(daysAgo: 1), context: context)
        ReadingDayStore.add(seconds: 60, pages: 1, progress: 0, bookID: bookID, on: date(daysAgo: 0), context: context)
        ReadingDayStore.add(seconds: 60, pages: 1, progress: 0, bookID: UUID(), on: date(daysAgo: 0), context: context)

        #expect(try context.fetch(FetchDescriptor<ReadingDay>()).count == 3)
        #expect(ReadingDayStore.records(for: bookID, context: context).count == 2)
        #expect(ReadingDayStore.records(since: Calendar.current.startOfDay(for: .now), context: context).count == 2)
    }

    @Test func nothingReadAddsNoRow() throws {
        let context = container.mainContext

        ReadingDayStore.add(seconds: 0, pages: 0, progress: 0, bookID: UUID(), context: context)

        #expect(try context.fetch(FetchDescriptor<ReadingDay>()).isEmpty)
    }

    @Test func deletingABookRemovesItsReadingTime() throws {
        let context = container.mainContext
        let storage = LibraryStorage(root: FileManager.default.temporaryDirectory.appendingPathComponent("ReadingDayStoreTests-\(UUID().uuidString)"))
        let book = Book(title: "A")
        context.insert(book)
        ReadingDayStore.add(seconds: 60, pages: 1, progress: 0, bookID: book.id, context: context)
        ReadingDayStore.add(seconds: 60, pages: 1, progress: 0, bookID: UUID(), context: context)

        BookActions.delete(book, storage: storage, context: context)

        #expect(try context.fetch(FetchDescriptor<ReadingDay>()).count == 1)
    }
}
