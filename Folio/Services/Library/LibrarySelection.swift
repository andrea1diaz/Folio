import Foundation
import Observation

/// The books ticked while the library is in select mode. Cards read it through small views for the tick and its trait, so
/// ticking one redraws those and the bar, not the cards.
@Observable
final class LibrarySelection {
    private(set) var isActive = false
    private(set) var ids: Set<UUID> = []

    var count: Int { ids.count }

    func contains(_ id: UUID) -> Bool { ids.contains(id) }

    /// Starts selecting, with `id` already ticked when it came from a card's menu.
    func begin(with id: UUID? = nil) {
        isActive = true
        ids = id.map { [$0] } ?? []
    }

    func toggle(_ id: UUID) {
        if !ids.insert(id).inserted { ids.remove(id) }
    }

    func selectAll(_ all: [UUID]) {
        ids = Set(all)
    }

    /// Unticks the books that are no longer shown.
    func keep(_ shown: [UUID]) {
        let kept = ids.intersection(shown)
        if kept != ids { ids = kept }
    }

    func clear() {
        ids = []
    }

    func end() {
        isActive = false
        ids = []
    }
}
