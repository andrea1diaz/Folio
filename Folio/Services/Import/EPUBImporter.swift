import Foundation
import OSLog
import SwiftData
import UIKit

enum ImportOutcome {
    case imported(Book)
    case duplicate(Book)
}

enum ImportError: Error {
    case unreadable
}

/// Everything the import works out away from the main actor, handed back as plain values.
private struct PreparedBook: Sendable {
    let id: UUID
    let fileName: String
    let contentHash: String
    let metadata: EPUBMetadata
    let coverFileName: String
    let accentRGB: Int?
}

enum EPUBImporter {
    /// Copies an EPUB into the library and creates its `Book`. A file already in the library
    /// (same content) is reported as a duplicate and nothing is copied.
    @MainActor
    static func importBook(from source: URL, storage: LibraryStorage = .shared, context: ModelContext) async throws -> ImportOutcome {
        let didAccess = source.startAccessingSecurityScopedResource()
        defer { if didAccess { source.stopAccessingSecurityScopedResource() } }

        let interval = AppLog.signposter.beginInterval("importBook")
        defer { AppLog.signposter.endInterval("importBook", interval) }

        let hash = try await FileHasher.sha256(of: source)
        if let existing = try existingBook(withHash: hash, in: context) { return .duplicate(existing) }

        let prepared = try await prepare(source: source, hash: hash, storage: storage)
        let book = Book(title: prepared.metadata.title, authors: prepared.metadata.authors, isbn: prepared.metadata.isbn)
        book.id = prepared.id
        book.language = prepared.metadata.language
        book.asin = prepared.metadata.asin
        book.fileName = prepared.fileName
        book.contentHash = prepared.contentHash
        book.coverFileName = prepared.coverFileName
        book.accentRGB = prepared.accentRGB
        context.insert(book)
        do {
            try context.save()
        } catch {
            context.rollback()
            storage.remove(fileName: prepared.fileName, coverFileName: prepared.coverFileName)
            AppLog.data.error("Import save failed: \(error.localizedDescription, privacy: .public)")
            throw ImportError.unreadable
        }
        return .imported(book)
    }

    @MainActor
    private static func existingBook(withHash hash: String, in context: ModelContext) throws -> Book? {
        var descriptor = FetchDescriptor<Book>(predicate: #Predicate { $0.contentHash == hash })
        descriptor.fetchLimit = 1
        return try context.fetch(descriptor).first
    }

    @concurrent nonisolated private static func prepare(source: URL, hash: String, storage: LibraryStorage) async throws -> PreparedBook {
        try storage.prepare()
        let id = UUID()
        let fileName = "\(id.uuidString).epub"
        let destination = storage.bookURL(fileName: fileName)

        do {
            try FileManager.default.copyItem(at: source, to: destination)
            var metadata = try await EPUBMetadataReader.read(from: destination)
            if metadata.title.isEmpty { metadata.title = source.deletingPathExtension().lastPathComponent }

            var coverFileName = ""
            var accentRGB: Int?
            if let jpeg = metadata.coverJPEG {
                coverFileName = "\(id.uuidString).jpg"
                try jpeg.write(to: storage.coversDirectory.appendingPathComponent(coverFileName), options: .atomic)
                accentRGB = UIImage(data: jpeg)?.cgImage.flatMap(DominantColor.rgb(of:))
            }
            return PreparedBook(
                id: id, fileName: fileName, contentHash: hash, metadata: metadata, coverFileName: coverFileName, accentRGB: accentRGB)
        } catch {
            storage.remove(fileName: fileName, coverFileName: "\(id.uuidString).jpg")
            AppLog.files.error("Import failed: \(error.localizedDescription, privacy: .public)")
            throw ImportError.unreadable
        }
    }
}
