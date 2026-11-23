import Foundation
import SwiftData
import Testing

@testable import Folio

@MainActor
struct AnnotationStoreTests {
    private let container: ModelContainer
    private let bookID = UUID()

    init() throws {
        container = try AppModelContainer.make(inMemory: true)
    }

    private func store(for id: UUID? = nil) -> AnnotationStore {
        AnnotationStore(bookID: id ?? bookID, context: container.mainContext)
    }

    @Test func aHighlightIsSavedAndReloadedForItsBook() {
        let store = store()
        store.addHighlight(locatorJSON: "{}", quote: "Hello", chapterTitle: "One", position: 0.2, color: .blue)

        let reloaded = self.store()

        #expect(reloaded.highlights.count == 1)
        #expect(reloaded.highlights.first?.quote == "Hello")
        #expect(reloaded.highlights.first?.color == .blue)
    }

    @Test func eachBookOnlySeesItsOwnAnnotations() {
        let other = UUID()
        store().addHighlight(locatorJSON: "{}", quote: "Mine", chapterTitle: "", position: 0.1, color: .pink)
        store(for: other).addHighlight(locatorJSON: "{}", quote: "Theirs", chapterTitle: "", position: 0.1, color: .pink)
        store(for: other).addBookmark(locatorJSON: "{}", chapterTitle: "", position: 0.5)

        let mine = store()

        #expect(mine.highlights.map(\.quote) == ["Mine"])
        #expect(mine.bookmarks.isEmpty)
    }

    @Test func highlightsAreKeptInReadingOrder() {
        let store = store()
        store.addHighlight(locatorJSON: "{}", quote: "Late", chapterTitle: "", position: 0.8, color: .green)
        store.addHighlight(locatorJSON: "{}", quote: "Early", chapterTitle: "", position: 0.1, color: .green)

        #expect(store.highlights.map(\.quote) == ["Early", "Late"])
        #expect(self.store().highlights.map(\.quote) == ["Early", "Late"])
    }

    @Test func colorAndCommentCanBeChanged() throws {
        let store = store()
        let highlight = store.addHighlight(locatorJSON: "{}", quote: "Q", chapterTitle: "", position: 0.1, color: .violet)

        store.setColor(.green, for: highlight)
        store.setComment("  Remember this \n", for: highlight)

        let saved = try #require(self.store().highlights.first)
        #expect(saved.color == .green)
        #expect(saved.comment == "Remember this")
    }

    @Test func undoBringsADeletedHighlightBackWithTheSameIdAndFields() throws {
        let store = store()
        let highlight = store.addHighlight(locatorJSON: "{\"a\":1}", quote: "Q", chapterTitle: "One", position: 0.3, color: .pink)
        store.setComment("Note to self", for: highlight)
        let id = highlight.id

        store.delete(highlight)
        #expect(store.highlights.isEmpty)
        #expect(self.store().highlights.isEmpty)
        store.undoDelete()

        let restored = try #require(store.highlights.first)
        #expect(restored.id == id)
        #expect(restored.quote == "Q")
        #expect(restored.comment == "Note to self")
        #expect(restored.color == .pink)
        #expect(restored.chapterTitle == "One")
        #expect(store.lastDeleted == nil)
        #expect(self.store().highlights.count == 1)
    }

    @Test func aPageCanOnlyBeBookmarkedOnce() throws {
        let store = store()

        #expect(store.addBookmark(locatorJSON: "{}", chapterTitle: "One", position: 0.4) != nil)
        #expect(store.addBookmark(locatorJSON: "{}", chapterTitle: "One", position: 0.40005) == nil)
        #expect(store.bookmarks.count == 1)
        #expect(store.bookmark(atPosition: 0.40005) != nil)
        #expect(store.bookmark(atPosition: 0.5) == nil)
    }

    @Test func theNextPageOfALongBookIsAnotherBookmark() {
        let store = store()
        let onePageOfAThousand = 0.001

        store.addBookmark(locatorJSON: "{}", chapterTitle: "", position: 0.4)

        #expect(store.bookmark(atPosition: 0.4 + onePageOfAThousand) == nil)
        #expect(store.addBookmark(locatorJSON: "{}", chapterTitle: "", position: 0.4 + onePageOfAThousand) != nil)
    }

    @Test func undoBringsARemovedBookmarkBack() throws {
        let store = store()
        let bookmark = try #require(store.addBookmark(locatorJSON: "{}", chapterTitle: "One", position: 0.4))
        let id = bookmark.id

        store.delete(bookmark)
        store.undoDelete()

        #expect(store.bookmarks.first?.id == id)
        #expect(self.store().bookmarks.count == 1)
    }

    @Test func eachUndoBringsBackOneDeletionNewestFirst() throws {
        let store = store()
        let highlight = store.addHighlight(locatorJSON: "{}", quote: "Q", chapterTitle: "", position: 0.1, color: .blue)
        let bookmark = try #require(store.addBookmark(locatorJSON: "{}", chapterTitle: "", position: 0.2))
        store.delete(highlight)
        store.delete(bookmark)

        store.undoDelete()
        #expect(store.bookmarks.count == 1)
        #expect(store.highlights.isEmpty)
        store.undoDelete()

        #expect(store.highlights.count == 1)
        #expect(store.lastDeleted == nil)
    }

    @Test func onlyTheLatestFiveDeletionsCanBeUndone() {
        let store = store()
        for index in 0..<7 {
            let highlight = store.addHighlight(locatorJSON: "{}", quote: "\(index)", chapterTitle: "", position: Double(index) / 10, color: .pink)
            store.delete(highlight)
        }

        for _ in 0..<7 { store.undoDelete() }

        #expect(store.highlights.map(\.quote) == ["2", "3", "4", "5", "6"])
    }

    @Test func dismissingTheUndoForgetsTheDeletion() {
        let store = store()
        let highlight = store.addHighlight(locatorJSON: "{}", quote: "Q", chapterTitle: "", position: 0.1, color: .blue)
        store.delete(highlight)

        store.dismissUndo()
        store.undoDelete()

        #expect(store.highlights.isEmpty)
    }

    @Test func everyHighlightColorHasAName() {
        #expect(HighlightColor.allCases.map(\.title) == ["Violet", "Blue", "Green", "Pink"])
    }
}
