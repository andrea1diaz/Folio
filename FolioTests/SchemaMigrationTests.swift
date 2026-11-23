import Foundation
import SwiftData
import Testing

@testable import Folio

@MainActor
struct SchemaMigrationTests {
    @Test func aVersionOneStoreOpensWithHighlightsAndBookmarks() throws {
        let url = FileManager.default.temporaryDirectory.appending(path: "\(UUID().uuidString).store")
        defer {
            for suffix in ["", "-wal", "-shm"] {
                try? FileManager.default.removeItem(at: URL(fileURLWithPath: url.path + suffix))
            }
        }

        let v1Config = ModelConfiguration(schema: Schema(versionedSchema: SchemaV1.self), url: url)
        let v1 = try ModelContainer(for: Schema(versionedSchema: SchemaV1.self), configurations: [v1Config])
        v1.mainContext.insert(Book(title: "Fourth Wing"))
        try v1.mainContext.save()

        let config = ModelConfiguration(schema: AppModelContainer.schema, url: url)
        let migrated = try ModelContainer(
            for: AppModelContainer.schema, migrationPlan: FolioMigrationPlan.self, configurations: [config])
        let context = migrated.mainContext
        context.insert(Highlight(bookID: UUID(), locatorJSON: "{}", quote: "q", chapterTitle: "c", color: .violet, position: 0.5))
        context.insert(Bookmark(bookID: UUID(), locatorJSON: "{}", chapterTitle: "c", position: 0.5))
        try context.save()

        #expect(try context.fetch(FetchDescriptor<Book>()).map(\.title) == ["Fourth Wing"])
        #expect(try context.fetch(FetchDescriptor<Highlight>()).count == 1)
        #expect(try context.fetch(FetchDescriptor<Bookmark>()).count == 1)
    }

    @Test func aVersionTwoStoreOpensWithReadingSessions() throws {
        let url = FileManager.default.temporaryDirectory.appending(path: "\(UUID().uuidString).store")
        defer {
            for suffix in ["", "-wal", "-shm"] {
                try? FileManager.default.removeItem(at: URL(fileURLWithPath: url.path + suffix))
            }
        }

        let v2Schema = Schema(versionedSchema: SchemaV2.self)
        let v2 = try ModelContainer(for: v2Schema, configurations: [ModelConfiguration(schema: v2Schema, url: url)])
        v2.mainContext.insert(Book(title: "Fourth Wing"))
        v2.mainContext.insert(Highlight(bookID: UUID(), locatorJSON: "{}", quote: "q", chapterTitle: "c", color: .blue, position: 0.5))
        try v2.mainContext.save()

        let migrated = try ModelContainer(
            for: AppModelContainer.schema, migrationPlan: FolioMigrationPlan.self,
            configurations: [ModelConfiguration(schema: AppModelContainer.schema, url: url)])
        let context = migrated.mainContext
        context.insert(ReadingSession(bookID: UUID(), startedAt: .now, stars: 4))
        try context.save()

        #expect(try context.fetch(FetchDescriptor<Book>()).map(\.title) == ["Fourth Wing"])
        #expect(try context.fetch(FetchDescriptor<Highlight>()).count == 1)
        #expect(try context.fetch(FetchDescriptor<ReadingSession>()).map(\.rating) == [8])
    }

    @Test func aVersionThreeStoreOpensWithBookData() throws {
        let url = FileManager.default.temporaryDirectory.appending(path: "\(UUID().uuidString).store")
        defer {
            for suffix in ["", "-wal", "-shm"] {
                try? FileManager.default.removeItem(at: URL(fileURLWithPath: url.path + suffix))
            }
        }

        let v3Schema = Schema(versionedSchema: SchemaV3.self)
        let v3 = try ModelContainer(for: v3Schema, configurations: [ModelConfiguration(schema: v3Schema, url: url)])
        v3.mainContext.insert(ReadingSession(bookID: UUID(), startedAt: .now, stars: 3))
        try v3.mainContext.save()

        let migrated = try ModelContainer(
            for: AppModelContainer.schema, migrationPlan: FolioMigrationPlan.self,
            configurations: [ModelConfiguration(schema: AppModelContainer.schema, url: url)])
        let context = migrated.mainContext
        var data = FetchedBookData(score: 4.5)
        data.warnings = [ContentWarning(name: "death", count: 3)]
        context.insert(BookDataSnapshot(bookID: UUID(), source: .fable, data: data))
        try context.save()

        #expect(try context.fetch(FetchDescriptor<ReadingSession>()).count == 1)
        #expect(try context.fetch(FetchDescriptor<BookDataSnapshot>()).first?.warnings == data.warnings)
    }
}
