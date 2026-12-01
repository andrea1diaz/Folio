import Foundation
import SwiftData
import Testing

@testable import Folio

@MainActor
struct HighlightFilterTests {
    private let container: ModelContainer
    private let store: AnnotationStore

    init() throws {
        container = try AppModelContainer.make(inMemory: true)
        store = AnnotationStore(bookID: UUID(), context: container.mainContext)
        let first = store.addHighlight(locatorJSON: "{}", quote: "The circus arrives", chapterTitle: "Opening", position: 0.1, color: .violet)
        store.setComment("Lovely first line", for: first)
        store.addHighlight(locatorJSON: "{}", quote: "Le Cirque des Rêves", chapterTitle: "Tents", position: 0.3, color: .green)
    }

    @Test func noQueryAndNoColorKeepEverything() {
        #expect(HighlightFilter.apply(store.highlights, query: "  ", color: nil).count == 2)
    }

    @Test func theQueryMatchesQuoteCommentAndChapterIgnoringCaseAndAccents() {
        #expect(HighlightFilter.apply(store.highlights, query: "CIRCUS", color: nil).map(\.color) == [.violet])
        #expect(HighlightFilter.apply(store.highlights, query: "lovely", color: nil).map(\.color) == [.violet])
        #expect(HighlightFilter.apply(store.highlights, query: "tents", color: nil).map(\.color) == [.green])
        #expect(HighlightFilter.apply(store.highlights, query: "reves", color: nil).map(\.color) == [.green])
    }

    @Test func aColorKeepsOnlyThatColorAndCombinesWithTheQuery() {
        #expect(HighlightFilter.apply(store.highlights, query: "", color: .green).count == 1)
        #expect(HighlightFilter.apply(store.highlights, query: "circus", color: .green).isEmpty)
    }
}
