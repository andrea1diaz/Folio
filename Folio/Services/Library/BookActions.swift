import Foundation
import OSLog
import SwiftData

/// What the person can do to a book from the library: change where they are with it, or delete it.
enum BookActions {
    /// Finished books are fully read, unread books start again from the first page.
    @MainActor
    static func setStatus(_ status: ReadingStatus, for book: Book, context: ModelContext) {
        book.status = status
        switch status {
        case .finished:
            book.progress = 1
        case .unread:
            book.progress = 0
            book.lastLocatorJSON = ""
        case .reading:
            break
        }
        context.saveOrLog()
    }

    /// Removes the book, its annotations and its files from Folio. The file in the Files app it came from is untouched.
    /// When the annotations can't be removed nothing is deleted, so none are left without a book.
    @MainActor
    @discardableResult
    static func delete(_ book: Book, storage: LibraryStorage = .shared, context: ModelContext) -> Bool {
        let bookID = book.id
        do {
            try context.delete(model: Highlight.self, where: #Predicate { $0.bookID == bookID })
            try context.delete(model: Bookmark.self, where: #Predicate { $0.bookID == bookID })
        } catch {
            AppLog.data.error("Deleting annotations failed, the book was kept: \(error.localizedDescription, privacy: .public)")
            return false
        }
        storage.remove(fileName: book.fileName, coverFileName: book.coverFileName)
        context.delete(book)
        context.saveOrLog()
        return true
    }
}
