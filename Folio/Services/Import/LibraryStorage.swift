import Foundation
import OSLog

/// Where the books and their covers live on disk. Tests pass a root of their own.
nonisolated struct LibraryStorage: Sendable {
    let root: URL

    var booksDirectory: URL { root.appendingPathComponent("Books", isDirectory: true) }
    var coversDirectory: URL { root.appendingPathComponent("Covers", isDirectory: true) }

    static let shared = LibraryStorage(
        root: URL.applicationSupportDirectory.appendingPathComponent("Folio", isDirectory: true))

    func bookURL(fileName: String) -> URL { booksDirectory.appendingPathComponent(fileName) }

    func coverURL(fileName: String) -> URL? {
        fileName.isEmpty ? nil : coversDirectory.appendingPathComponent(fileName)
    }

    func prepare() throws {
        try FileManager.default.createDirectory(at: booksDirectory, withIntermediateDirectories: true)
        try FileManager.default.createDirectory(at: coversDirectory, withIntermediateDirectories: true)
    }

    func remove(fileName: String, coverFileName: String) {
        remove(at: bookURL(fileName: fileName))
        if let cover = coverURL(fileName: coverFileName) { remove(at: cover) }
    }

    private func remove(at url: URL) {
        do {
            try FileManager.default.removeItem(at: url)
        } catch CocoaError.fileNoSuchFile {
            return
        } catch {
            AppLog.files.error("Remove failed: \(error.localizedDescription, privacy: .public)")
        }
    }
}
