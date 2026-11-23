import Foundation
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

    /// Removes the book and its files from Folio. The file in the Files app it came from is untouched.
    @MainActor
    static func delete(_ book: Book, storage: LibraryStorage = .shared, context: ModelContext) {
        storage.remove(fileName: book.fileName, coverFileName: book.coverFileName)
        context.delete(book)
        context.saveOrLog()
    }
}
