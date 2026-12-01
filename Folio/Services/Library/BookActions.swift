import Foundation
import OSLog
import SwiftData

/// What the person can do to a book from the library: change where they are with it, rename it, edit its details or delete it.
enum BookActions {
    /// Finished books are fully read and get their read-through closed, unread books start again from the first page and
    /// drop a read-through still going. Returns the read-through that was just finished.
    @MainActor
    @discardableResult
    static func setStatus(_ status: ReadingStatus, for book: Book, context: ModelContext) -> ReadingSession? {
        let previous = book.status
        var finished: ReadingSession?
        book.status = status
        switch status {
        case .finished:
            book.progress = 1
            if previous != .finished { finished = ReadingLog.finish(book, context: context) }
        case .unread:
            book.progress = 0
            book.lastLocatorJSON = ""
            ReadingLog.dropOpenSession(for: book.id, context: context)
        case .reading:
            break
        }
        context.saveOrLog()
        return finished
    }

    /// Gives the book a new title, which a book data lookup leaves alone from then on. A blank title is ignored, so a book
    /// is never left without one.
    @MainActor
    static func rename(_ book: Book, to title: String, context: ModelContext) {
        let trimmed = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty, trimmed != book.title else { return }
        book.title = trimmed
        book.titleEdited = true
        context.saveOrLog()
    }

    /// Saves the edited details. When the lookup would now ask for a different book, the stored book data is dropped so
    /// it can be looked up again. Returns whether that happened, false too when the draft can't be saved.
    @MainActor
    @discardableResult
    static func updateDetails(of book: Book, to draft: BookDetailsDraft, context: ModelContext) -> Bool {
        guard draft.problem == nil, let isbn = draft.normalizedISBN, let asin = draft.normalizedASIN else { return false }
        let needsNewBookData = draft.needsNewBookData(for: book)
        if draft.trimmedTitle != book.title {
            book.title = draft.trimmedTitle
            book.titleEdited = true
        }
        if draft.changesAuthors(of: book) { book.authors = draft.authorList }
        book.isbn = isbn
        book.asin = asin
        book.language = draft.language
        if needsNewBookData {
            do {
                try BookDataStore.deleteAll(for: book.id, context: context)
            } catch {
                AppLog.data.error("Dropping stale book data failed: \(error.localizedDescription, privacy: .public)")
            }
        }
        context.saveOrLog()
        return needsNewBookData
    }

    /// Changes where each book stands, with no review sheet: the person can rate a finished book from its details.
    @MainActor
    static func setStatus(_ status: ReadingStatus, for books: [Book], context: ModelContext) {
        for book in books { setStatus(status, for: book, context: context) }
    }

    /// Deletes each book that can be deleted and returns how many couldn't be, which are kept.
    @MainActor
    static func delete(_ books: [Book], storage: LibraryStorage = .shared, context: ModelContext) -> Int {
        books.count { !delete($0, storage: storage, context: context) }
    }

    /// Removes the book, its annotations, reading log, reading time, book data and files from Folio. The file in the Files app it came from is untouched.
    /// When they can't be removed nothing is deleted, so none are left without a book.
    @MainActor
    @discardableResult
    static func delete(_ book: Book, storage: LibraryStorage = .shared, context: ModelContext) -> Bool {
        let bookID = book.id
        do {
            try context.delete(model: Highlight.self, where: #Predicate { $0.bookID == bookID })
            try context.delete(model: Bookmark.self, where: #Predicate { $0.bookID == bookID })
            try ReadingLog.deleteAll(for: bookID, context: context)
            try BookDataStore.deleteAll(for: bookID, context: context)
            try ReadingDayStore.deleteAll(for: bookID, context: context)
        } catch {
            AppLog.data.error("Deleting annotations, reading log and book data failed, the book was kept: \(error.localizedDescription, privacy: .public)")
            return false
        }
        storage.remove(fileName: book.fileName, coverFileName: book.coverFileName)
        context.delete(book)
        context.saveOrLog()
        return true
    }
}
