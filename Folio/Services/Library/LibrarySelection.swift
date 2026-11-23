import Foundation
import Observation

/// The books ticked while the library is in select mode. Cards read it only while it is active, so ticking one redraws that card.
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

    func clear() {
        ids = []
    }

    func end() {
        isActive = false
        ids = []
    }
}
