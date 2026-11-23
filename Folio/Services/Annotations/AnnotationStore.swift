import Foundation
import OSLog
import Observation
import SwiftData

/// The highlights and bookmarks of the book being read. It loads once and keeps them in memory, so the
/// reader needs no live query that would re-run after every progress save.
@MainActor
@Observable
final class AnnotationStore {
    /// Two locations closer than this, as a share of the book, count as the same page. It stays well under one page
    /// of a long book, and a page seen again lands on the same position.
    static let samePageTolerance = 0.0002
    /// How many deletions can be undone while the undo prompt is up.
    private static let undoDepth = 5
    private static let highlightOrder = [SortDescriptor(\Highlight.position), SortDescriptor(\Highlight.createdAt)]
    private static let bookmarkOrder = [SortDescriptor(\Bookmark.position), SortDescriptor(\Bookmark.createdAt)]

    let bookID: UUID
    private(set) var highlights: [Highlight] = []
    private(set) var bookmarks: [Bookmark] = []
    private var deleted: [DeletedAnnotation] = []
    /// Counts deletions, so each undo prompt gets its own timer.
    private(set) var undoToken = 0
    @ObservationIgnored private let context: ModelContext

    init(bookID: UUID, context: ModelContext) {
        self.bookID = bookID
        self.context = context
        load()
    }

    /// The deletion Undo would bring back.
    var lastDeleted: DeletedAnnotation? { deleted.last }

    private func load() {
        let id = bookID
        do {
            var highlightFetch = FetchDescriptor<Highlight>(predicate: #Predicate { $0.bookID == id })
            highlightFetch.sortBy = Self.highlightOrder
            highlights = try context.fetch(highlightFetch)
            var bookmarkFetch = FetchDescriptor<Bookmark>(predicate: #Predicate { $0.bookID == id })
            bookmarkFetch.sortBy = Self.bookmarkOrder
            bookmarks = try context.fetch(bookmarkFetch)
        } catch {
            AppLog.data.error("Annotations fetch failed: \(error.localizedDescription, privacy: .public)")
        }
    }

    // MARK: - Highlights

    @discardableResult
    func addHighlight(locatorJSON: String, quote: String, chapterTitle: String, position: Double, color: HighlightColor) -> Highlight {
        let highlight = Highlight(
            bookID: bookID, locatorJSON: locatorJSON, quote: quote, chapterTitle: chapterTitle, color: color, position: position)
        insert(highlight)
        return highlight
    }

    func highlight(id: UUID) -> Highlight? {
        highlights.first { $0.id == id }
    }

    func setColor(_ color: HighlightColor, for highlight: Highlight) {
        highlight.color = color
        context.saveOrLog()
    }

    func setComment(_ comment: String, for highlight: Highlight) {
        highlight.comment = comment.trimmingCharacters(in: .whitespacesAndNewlines)
        context.saveOrLog()
    }

    func delete(_ highlight: Highlight) {
        let snapshot = DeletedAnnotation.highlight(
            id: highlight.id, locatorJSON: highlight.locatorJSON, quote: highlight.quote, chapterTitle: highlight.chapterTitle,
            color: highlight.color, comment: highlight.comment, position: highlight.position, createdAt: highlight.createdAt)
        highlights.removeAll { $0.id == highlight.id }
        remove(highlight, remembering: snapshot)
    }

    private func insert(_ highlight: Highlight) {
        context.insert(highlight)
        context.saveOrLog()
        highlights.append(highlight)
        highlights.sort(using: Self.highlightOrder)
    }

    // MARK: - Bookmarks

    func bookmark(atPosition position: Double) -> Bookmark? {
        bookmarks.first { abs($0.position - position) < Self.samePageTolerance }
    }

    /// Saves the page unless it already has a bookmark, which is returned as nil.
    @discardableResult
    func addBookmark(locatorJSON: String, chapterTitle: String, position: Double) -> Bookmark? {
        guard bookmark(atPosition: position) == nil else { return nil }
        let bookmark = Bookmark(bookID: bookID, locatorJSON: locatorJSON, chapterTitle: chapterTitle, position: position)
        insert(bookmark)
        return bookmark
    }

    func delete(_ bookmark: Bookmark) {
        let snapshot = DeletedAnnotation.bookmark(
            id: bookmark.id, locatorJSON: bookmark.locatorJSON, chapterTitle: bookmark.chapterTitle,
            position: bookmark.position, createdAt: bookmark.createdAt)
        bookmarks.removeAll { $0.id == bookmark.id }
        remove(bookmark, remembering: snapshot)
    }

    private func insert(_ bookmark: Bookmark) {
        context.insert(bookmark)
        context.saveOrLog()
        bookmarks.append(bookmark)
        bookmarks.sort(using: Self.bookmarkOrder)
    }

    // MARK: - Undo

    private func remove(_ model: some PersistentModel, remembering snapshot: DeletedAnnotation) {
        context.delete(model)
        context.saveOrLog()
        deleted.append(snapshot)
        if deleted.count > Self.undoDepth { deleted.removeFirst() }
        undoToken += 1
    }

    /// Brings back the most recent deletion, then the one before it on the next call.
    func undoDelete() {
        guard let restored = deleted.popLast() else { return }
        switch restored {
        case .highlight(let id, let locatorJSON, let quote, let chapterTitle, let color, let comment, let position, let createdAt):
            insert(
                Highlight(
                    id: id, bookID: bookID, locatorJSON: locatorJSON, quote: quote, chapterTitle: chapterTitle, color: color,
                    comment: comment, position: position, createdAt: createdAt))
        case .bookmark(let id, let locatorJSON, let chapterTitle, let position, let createdAt):
            insert(
                Bookmark(
                    id: id, bookID: bookID, locatorJSON: locatorJSON, chapterTitle: chapterTitle, position: position,
                    createdAt: createdAt))
        }
    }

    /// Forgets every pending undo, once the prompt has gone.
    func dismissUndo() {
        deleted.removeAll()
    }

    // MARK: - Export

    func exportMarkdown(title: String, authors: String) -> String {
        MarkdownExport.markdown(
            title: title, authors: authors,
            highlights: highlights.map {
                MarkdownExport.Highlight(quote: $0.quote, chapterTitle: $0.chapterTitle, colorTitle: $0.color.title, comment: $0.comment)
            },
            bookmarks: bookmarks.map { MarkdownExport.Bookmark(chapterTitle: $0.chapterTitle, position: $0.position) })
    }
}
