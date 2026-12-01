import Foundation
import SwiftData
import Testing

@testable import Folio

@MainActor
final class ReaderAnnotationsTests {
    private let container: ModelContainer
    private let defaults: UserDefaults
    private let suiteName = "ReaderAnnotationsTests-\(UUID().uuidString)"
    private let bookID = UUID()

    init() throws {
        container = try AppModelContainer.make(inMemory: true)
        defaults = try #require(UserDefaults(suiteName: suiteName))
    }

    deinit {
        UserDefaults(suiteName: suiteName)?.removePersistentDomain(forName: suiteName)
    }

    private func annotations(
        controller: ReaderController = ReaderController(), hasDefinition: @escaping @MainActor (String) -> Bool = { _ in true }
    ) -> ReaderAnnotations {
        ReaderAnnotations(
            store: AnnotationStore(bookID: bookID, context: container.mainContext), controller: controller,
            defaults: defaults, bookTitle: "The Book", authors: "Jane Author", hasDefinition: hasDefinition,
            chapterTitle: { _, title in title ?? "Looked up" })
    }

    private func selection(title: String? = nil) -> SelectionSnapshot {
        SelectionSnapshot(locatorJSON: "{}", quote: "Hello", href: "ch1.xhtml", title: title, position: 0.2, frame: nil)
    }

    @Test func highlightingASelectionSavesItInTheChosenColorWithItsChapter() async throws {
        let annotations = annotations()

        await annotations.highlight(selection(), color: .green)

        let saved = try #require(annotations.store.highlights.first)
        #expect(saved.quote == "Hello")
        #expect(saved.color == .green)
        #expect(saved.chapterTitle == "Looked up")
    }

    @Test func theChosenColorIsRememberedAsTheLastOne() {
        let annotations = annotations()
        let highlight = annotations.store.addHighlight(locatorJSON: "{}", quote: "Q", chapterTitle: "", position: 0.1, color: .violet)
        annotations.tapHighlight(id: highlight.id, frame: nil)

        annotations.choose(.pink)

        #expect(self.annotations().lastColor == .pink)
        #expect(annotations.popover == nil)
    }

    @Test func choosingAColorOnATappedHighlightChangesIt() {
        let annotations = annotations()
        let highlight = annotations.store.addHighlight(locatorJSON: "{}", quote: "Q", chapterTitle: "", position: 0.1, color: .violet)
        annotations.tapHighlight(id: highlight.id, frame: nil)
        #expect(annotations.popoverColor == .violet)

        annotations.choose(.blue)

        #expect(highlight.color == .blue)
    }

    @Test func deletingATappedHighlightCanBeUndone() {
        let annotations = annotations()
        let highlight = annotations.store.addHighlight(locatorJSON: "{}", quote: "Q", chapterTitle: "", position: 0.1, color: .violet)
        let id = highlight.id
        annotations.tapHighlight(id: id, frame: nil)

        annotations.deleteHighlight()
        #expect(annotations.store.highlights.isEmpty)
        annotations.undoDelete()

        #expect(annotations.store.highlights.first?.id == id)
    }

    @Test func aCommentIsSavedOnTheTappedHighlight() {
        let annotations = annotations()
        let highlight = annotations.store.addHighlight(locatorJSON: "{}", quote: "Q", chapterTitle: "", position: 0.1, color: .blue)
        annotations.tapHighlight(id: highlight.id, frame: nil)
        #expect(!annotations.popoverHasComment)

        annotations.comment()
        #expect(annotations.editingComment === highlight)
        annotations.saveComment("  Think about this ")

        #expect(highlight.comment == "Think about this")
        #expect(annotations.editingComment == nil)
        annotations.tapHighlight(id: highlight.id, frame: nil)
        #expect(annotations.popoverHasComment)
    }

    @Test func cancellingACommentLeavesTheHighlightAsItWas() {
        let annotations = annotations()
        let highlight = annotations.store.addHighlight(locatorJSON: "{}", quote: "Q", chapterTitle: "", position: 0.1, color: .blue)
        annotations.tapHighlight(id: highlight.id, frame: nil)
        annotations.comment()

        annotations.cancelComment()

        #expect(highlight.comment.isEmpty)
        #expect(annotations.editingComment == nil)
    }

    @Test func theCurrentPageKnowsWhetherItIsBookmarkedAndTogglingRemovesIt() {
        let controller = ReaderController()
        let annotations = annotations(controller: controller)
        controller.currentLocation = ReaderLocation(locatorJSON: "{}", href: "ch1.xhtml", title: "One", position: 0.4)
        #expect(!annotations.bookmarks.isCurrentPageBookmarked)
        annotations.store.addBookmark(locatorJSON: "{}", chapterTitle: "One", position: 0.4)
        #expect(annotations.bookmarks.isCurrentPageBookmarked)

        annotations.bookmarks.toggle()

        #expect(!annotations.bookmarks.isCurrentPageBookmarked)
        #expect(annotations.store.lastDeleted?.message == "Bookmark removed")
    }

    @Test func tappingBookmarkTwiceWhileTheChapterIsLookedUpSavesItOnce() async {
        let controller = ReaderController()
        let annotations = annotations(controller: controller)
        let location = ReaderLocation(locatorJSON: "{}", href: "ch1.xhtml", title: "One", position: 0.4)

        async let first: Void = annotations.bookmarks.add(location)
        async let second: Void = annotations.bookmarks.add(location)
        _ = await (first, second)

        #expect(annotations.store.bookmarks.count == 1)
    }

    @Test func sharingAHighlightNamesTheBookAndChapterButNeverTheComment() async throws {
        let annotations = annotations()
        await annotations.highlight(selection(title: "One"), color: .green)
        let highlight = try #require(annotations.store.highlights.first)
        annotations.setComment("Private thought", for: highlight)

        annotations.tapHighlight(id: highlight.id, frame: nil)

        let text = try #require(annotations.popoverShareText)
        #expect(text == "“Hello”\n\nThe Book by Jane Author, One")
        #expect(!text.contains("Private thought"))
    }

    @Test func lookingUpASelectionOpensTheDictionaryAndClosesThePopover() {
        let annotations = annotations()
        annotations.select(selection())

        annotations.lookUpPassage()

        #expect(annotations.lookUp == LookUpTerm(text: "Hello"))
        #expect(annotations.popover == nil)
    }

    @Test func sharingASelectionUsesItsTitleElseTheChapterBeingRead() throws {
        let controller = ReaderController()
        controller.currentLocation = ReaderLocation(locatorJSON: "{}", href: "ch1.xhtml", title: "Reading now", position: 0.2)
        let annotations = annotations(controller: controller)

        annotations.select(selection(title: "From the selection"))
        #expect(annotations.popoverShareText == "“Hello”\n\nThe Book by Jane Author, From the selection")

        annotations.select(selection())
        #expect(annotations.popoverShareText == "“Hello”\n\nThe Book by Jane Author, Reading now")
    }

    @Test func lookUpIsOfferedOnlyWhenTheDictionaryHasThePassage() {
        let annotations = annotations(hasDefinition: { $0 == "Hello" })

        annotations.select(selection())
        #expect(annotations.popoverCanLookUp)

        annotations.select(SelectionSnapshot(locatorJSON: "{}", quote: "A whole long sentence", href: "ch1.xhtml", title: nil, position: 0.2, frame: nil))
        #expect(!annotations.popoverCanLookUp)
    }
}
