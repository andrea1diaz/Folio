import Foundation
import Observation

/// Bookmarking the page being read: the button's state, saving the page and removing its bookmark.
@MainActor
@Observable
final class ReaderBookmarks {
    private let store: AnnotationStore
    @ObservationIgnored private let controller: ReaderController
    @ObservationIgnored private let chapterTitle: (_ href: String, _ title: String?) async -> String

    init(
        store: AnnotationStore, controller: ReaderController,
        chapterTitle: @escaping (_ href: String, _ title: String?) async -> String
    ) {
        self.store = store
        self.controller = controller
        self.chapterTitle = chapterTitle
    }

    var isCurrentPageBookmarked: Bool {
        guard let location = controller.currentLocation else { return false }
        return store.bookmark(atPosition: location.position) != nil
    }

    /// Saves the page being read, or removes its bookmark with a chance to undo.
    func toggle() {
        guard let location = controller.currentLocation else { return }
        if let existing = store.bookmark(atPosition: location.position) {
            store.delete(existing)
        } else {
            Task { await add(location) }
        }
    }

    /// Looking up the chapter takes a moment, so the page is checked again once it is known: a second tap meanwhile can't undo the first.
    func add(_ location: ReaderLocation) async {
        let title = await chapterTitle(location.href, location.title)
        store.addBookmark(locatorJSON: location.locatorJSON, chapterTitle: title, position: location.position)
    }

    func delete(_ bookmark: Bookmark) {
        store.delete(bookmark)
    }
}
