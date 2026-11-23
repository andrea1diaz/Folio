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
}
