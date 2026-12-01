import Foundation
import SwiftData
import Testing

@testable import Folio

@MainActor
struct SchemaMigrationTests {
    /// Fills a store at an old version, then opens it the way the app does and hands over its context.
    private func migrate(
        from version: any VersionedSchema.Type, fill: (ModelContext) throws -> Void, check: (ModelContext) throws -> Void
    ) throws {
        let url = FileManager.default.temporaryDirectory.appending(path: "\(UUID().uuidString).store")
        defer {
            for suffix in ["", "-wal", "-shm"] {
                try? FileManager.default.removeItem(at: URL(fileURLWithPath: url.path + suffix))
            }
        }
        let oldSchema = Schema(versionedSchema: version)
        let old = try ModelContainer(for: oldSchema, configurations: [ModelConfiguration(schema: oldSchema, url: url)])
        try fill(old.mainContext)
        try old.mainContext.save()

        let migrated = try ModelContainer(
            for: AppModelContainer.schema, migrationPlan: FolioMigrationPlan.self,
            configurations: [ModelConfiguration(schema: AppModelContainer.schema, url: url)])
        try check(migrated.mainContext)
    }

    @Test func aVersionOneStoreOpensWithHighlightsAndBookmarks() throws {
        try migrate(from: SchemaV1.self) { context in
            context.insert(SchemaV1.Book(title: "Fourth Wing"))
        } check: { context in
            context.insert(Highlight(bookID: UUID(), locatorJSON: "{}", quote: "q", chapterTitle: "c", color: .violet, position: 0.5))
            context.insert(Bookmark(bookID: UUID(), locatorJSON: "{}", chapterTitle: "c", position: 0.5))
            try context.save()

            #expect(try context.fetch(FetchDescriptor<Book>()).map(\.title) == ["Fourth Wing"])
            #expect(try context.fetch(FetchDescriptor<Highlight>()).count == 1)
            #expect(try context.fetch(FetchDescriptor<Bookmark>()).count == 1)
        }
    }

    @Test func aVersionTwoStoreOpensWithReadingSessions() throws {
        try migrate(from: SchemaV2.self) { context in
            context.insert(SchemaV1.Book(title: "Fourth Wing"))
            context.insert(Highlight(bookID: UUID(), locatorJSON: "{}", quote: "q", chapterTitle: "c", color: .blue, position: 0.5))
        } check: { context in
            context.insert(ReadingSession(bookID: UUID(), startedAt: .now, stars: 4))
            try context.save()

            #expect(try context.fetch(FetchDescriptor<Book>()).map(\.title) == ["Fourth Wing"])
            #expect(try context.fetch(FetchDescriptor<Highlight>()).count == 1)
            #expect(try context.fetch(FetchDescriptor<ReadingSession>()).map(\.rating) == [8])
        }
    }

    @Test func aVersionThreeStoreOpensWithBookData() throws {
        var data = FetchedBookData(score: 4.5)
        data.warnings = [ContentWarning(name: "death", count: 3)]
        try migrate(from: SchemaV3.self) { context in
            context.insert(ReadingSession(bookID: UUID(), startedAt: .now, stars: 3))
        } check: { context in
            context.insert(BookDataSnapshot(bookID: UUID(), source: .fable, data: data))
            try context.save()

            #expect(try context.fetch(FetchDescriptor<ReadingSession>()).count == 1)
            #expect(try context.fetch(FetchDescriptor<BookDataSnapshot>()).first?.warnings == data.warnings)
        }
    }

    @Test func aVersionFourStoreOpensWithReadingDays() throws {
        try migrate(from: SchemaV4.self) { context in
            context.insert(SchemaV1.Book(title: "Fourth Wing"))
            context.insert(SchemaV4.BookDataSnapshot(bookID: UUID(), source: .fable, tags: ["Fantasy"]))
        } check: { context throws in
            ReadingDayStore.add(seconds: 120, pages: 2, progress: 0.01, bookID: UUID(), context: context)

            #expect(try context.fetch(FetchDescriptor<Book>()).map(\.title) == ["Fourth Wing"])
            let snapshot = try context.fetch(FetchDescriptor<BookDataSnapshot>()).first
            #expect(snapshot?.tags == ["Fantasy"])
            #expect(snapshot?.moods == [])
            #expect(try context.fetch(FetchDescriptor<ReadingDay>()).first?.seconds == 120)
        }
    }

    @Test func aVersionFiveStoreOpensWithMoods() throws {
        var data = FetchedBookData()
        data.moods = ["dark", "tense"]
        try migrate(from: SchemaV5.self) { context in
            context.insert(SchemaV4.BookDataSnapshot(bookID: UUID(), source: .hardcover, tags: ["Thriller"]))
        } check: { context throws in
            context.insert(BookDataSnapshot(bookID: UUID(), source: .hardcover, data: data))
            try context.save()

            let snapshots = try context.fetch(FetchDescriptor<BookDataSnapshot>())
            #expect(snapshots.first { $0.tags == ["Thriller"] }?.moods == [])
            #expect(snapshots.first { !$0.moods.isEmpty }?.moods == ["dark", "tense"])
        }
    }

    @Test func aVersionSixStoreOpensWithAnEmptySynopsis() throws {
        try migrate(from: SchemaV6.self) { context in
            context.insert(SchemaV6.BookDataSnapshot(bookID: UUID(), source: .hardcover, moods: ["Dark"]))
        } check: { context throws in
            let snapshot = try context.fetch(FetchDescriptor<BookDataSnapshot>()).first
            #expect(snapshot?.moods == ["Dark"])
            #expect(snapshot?.synopsis == "")
        }
    }

    @Test func aVersionSevenStoreOpensWithTitlesNotMarkedEdited() throws {
        try migrate(from: SchemaV7.self) { context in
            context.insert(SchemaV1.Book(title: "Fourth Wing"))
        } check: { context throws in
            let book = try context.fetch(FetchDescriptor<Book>()).first
            #expect(book?.title == "Fourth Wing")
            #expect(book?.titleEdited == false)
        }
    }

    @Test func aVersionEightStoreOpensWithAnEmptyAsin() throws {
        try migrate(from: SchemaV8.self) { context in
            let book = SchemaV8.Book(title: "Unbound")
            book.titleEdited = true
            context.insert(book)
        } check: { context throws in
            let book = try context.fetch(FetchDescriptor<Book>()).first
            #expect(book?.titleEdited == true)
            #expect(book?.asin == "")
        }
    }
}
