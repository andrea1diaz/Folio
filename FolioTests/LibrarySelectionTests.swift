import Foundation
import Testing

@testable import Folio

@MainActor
struct LibrarySelectionTests {
    @Test func startsIdleAndBeginsWithAnOptionalBook() {
        let selection = LibrarySelection()
        let id = UUID()

        #expect(!selection.isActive)

        selection.begin(with: id)

        #expect(selection.isActive)
        #expect(selection.contains(id))
        #expect(selection.count == 1)
    }

    @Test func togglingTicksAndUnticks() {
        let selection = LibrarySelection()
        let id = UUID()
        selection.begin()

        selection.toggle(id)
        #expect(selection.contains(id))

        selection.toggle(id)
        #expect(!selection.contains(id))
    }

    @Test func selectAllAndClearKeepSelectingActive() {
        let selection = LibrarySelection()
        let ids = [UUID(), UUID(), UUID()]
        selection.begin()

        selection.selectAll(ids)
        #expect(selection.count == 3)

        selection.clear()
        #expect(selection.count == 0)
        #expect(selection.isActive)
    }

    @Test func keepingUnticksHiddenBooksAndStaysActive() {
        let selection = LibrarySelection()
        let shown = UUID()
        let hidden = UUID()
        selection.begin(with: shown)
        selection.toggle(hidden)

        selection.keep([shown])

        #expect(selection.isActive)
        #expect(selection.contains(shown))
        #expect(!selection.contains(hidden))
    }

    @Test func endingForgetsTheSelection() {
        let selection = LibrarySelection()
        selection.begin(with: UUID())

        selection.end()

        #expect(!selection.isActive)
        #expect(selection.count == 0)
    }
}
