import Foundation
import OSLog
import Observation
import SwiftData

/// Imports the files the person picks or opens in Folio, says how it went, then looks each new book up in Fable and Hardcover.
@Observable
final class ImportSession {
    private(set) var isImporting = false
    /// A sentence about the last import, shown once and then cleared by the screen.
    var summary: String?

    private let client: any HTTPClient
    private let tokens: any TokenStore
    /// Files handed over while an import runs join it, so none is dropped.
    @ObservationIgnored private var pending: [URL] = []
    /// Imported books waiting for their lookup, one at a time so the sources aren't flooded.
    @ObservationIgnored private var toLookUp: [Book] = []
    @ObservationIgnored private var isLookingUp = false

    init(client: any HTTPClient = URLSessionClient(), tokens: any TokenStore = KeychainTokenStore.hardcover) {
        self.client = client
        self.tokens = tokens
    }

    /// Returns once the files are in and the new books were looked up. The library shows them as soon as they are in.
    func importFiles(_ urls: [URL], context: ModelContext, storage: LibraryStorage = .shared) async {
        guard !urls.isEmpty else { return }
        pending.append(contentsOf: urls)
        guard !isImporting else { return }
        await importPending(context: context, storage: storage)
        await lookUpNewBooks(context: context)
    }

    private func importPending(context: ModelContext, storage: LibraryStorage) async {
        isImporting = true
        defer { isImporting = false }

        var imported = 0
        var duplicates = 0
        var failed = 0
        while !pending.isEmpty {
            let url = pending.removeFirst()
            do {
                switch try await EPUBImporter.importBook(from: url, storage: storage, context: context) {
                case .imported(let book):
                    imported += 1
                    toLookUp.append(book)
                case .duplicate: duplicates += 1
                }
            } catch {
                failed += 1
                AppLog.files.error("Import failed: \(String(describing: type(of: error)), privacy: .public)")
            }
        }
        summary = Self.summary(imported: imported, duplicates: duplicates, failed: failed)
    }

    /// Stores what the sources know and, the first time one finds the book, its cleaner title. A lookup already
    /// running takes the books imported meanwhile.
    private func lookUpNewBooks(context: ModelContext) async {
        guard !isLookingUp else { return }
        isLookingUp = true
        defer { isLookingUp = false }
        while !toLookUp.isEmpty {
            let book = toLookUp.removeFirst()
            // The book can be deleted before its turn.
            guard !book.isDeleted, book.modelContext != nil else { continue }
            await BookDataLookup(client: client).refresh(book, tokens: tokens, context: context)
        }
    }

    /// The EPUB files among what was dropped on the library.
    static func epubFiles(in urls: [URL]) -> [URL] {
        urls.filter { $0.isFileURL && $0.pathExtension.lowercased() == "epub" }
    }

    static func summary(imported: Int, duplicates: Int, failed: Int) -> String {
        var parts: [String] = []
        if imported > 0 { parts.append(imported == 1 ? "Added 1 book." : "Added \(imported) books.") }
        if duplicates > 0 { parts.append(duplicates == 1 ? "1 was already in your library." : "\(duplicates) were already in your library.") }
        if failed > 0 {
            parts.append(failed == 1 ? "1 file couldn't be added. Only DRM-free EPUBs work." : "\(failed) files couldn't be added. Only DRM-free EPUBs work.")
        }
        return parts.joined(separator: " ")
    }
}
