import Foundation
import SwiftData
import Testing

@testable import Folio

@MainActor
struct EPUBImporterTests {
    private final class BundleToken {}

    private let container: ModelContainer
    private let storage = LibraryStorage(root: FileManager.default.temporaryDirectory.appendingPathComponent("EPUBImporterTests-\(UUID().uuidString)"))

    init() throws {
        container = try AppModelContainer.make(inMemory: true)
    }

    private func fixture() throws -> URL {
        try #require(Bundle(for: BundleToken.self).url(forResource: "minimal", withExtension: "epub"))
    }

    @Test func importingReadsTheBooksMetadataAndCover() async throws {
        let context = container.mainContext
        defer { try? FileManager.default.removeItem(at: storage.root) }

        let outcome = try await EPUBImporter.importBook(from: fixture(), storage: storage, context: context)

        guard case .imported(let book) = outcome else {
            Issue.record("expected an import")
            return
        }
        #expect(book.title == "Test Book")
        #expect(book.authors == ["Jane Author"])
        #expect(book.language == "en")
        #expect(book.isbn == "9781665954907")
        #expect(FileManager.default.fileExists(atPath: storage.bookURL(fileName: book.fileName).path))
        #expect(storage.coverURL(fileName: book.coverFileName).map { FileManager.default.fileExists(atPath: $0.path) } == true)
        #expect(book.accentRGB != nil)
    }

    @Test func importingTheSameFileTwiceReportsADuplicate() async throws {
        let context = container.mainContext
        defer { try? FileManager.default.removeItem(at: storage.root) }
        _ = try await EPUBImporter.importBook(from: fixture(), storage: storage, context: context)

        let second = try await EPUBImporter.importBook(from: fixture(), storage: storage, context: context)

        guard case .duplicate = second else {
            Issue.record("expected a duplicate")
            return
        }
        #expect(try context.fetch(FetchDescriptor<Book>()).count == 1)
        #expect(try FileManager.default.contentsOfDirectory(atPath: storage.booksDirectory.path).count == 1)
    }

    @Test func aFileThatIsNotAnEpubFailsAndLeavesNothingBehind() async throws {
        let context = container.mainContext
        let bogus = FileManager.default.temporaryDirectory.appendingPathComponent("bogus-\(UUID().uuidString).epub")
        try Data("not a zip".utf8).write(to: bogus)
        defer {
            try? FileManager.default.removeItem(at: bogus)
            try? FileManager.default.removeItem(at: storage.root)
        }

        await #expect(throws: ImportError.self) {
            _ = try await EPUBImporter.importBook(from: bogus, storage: storage, context: context)
        }

        #expect(try context.fetch(FetchDescriptor<Book>()).isEmpty)
        #expect(try FileManager.default.contentsOfDirectory(atPath: storage.booksDirectory.path).isEmpty)
    }

    @Test func theImportSummaryReadsAsASentence() {
        #expect(ImportSession.summary(imported: 2, duplicates: 1, failed: 0) == "Added 2 books. 1 was already in your library.")
        #expect(ImportSession.summary(imported: 1, duplicates: 0, failed: 1) == "Added 1 book. 1 file couldn't be added. Only DRM-free EPUBs work.")
    }
}
