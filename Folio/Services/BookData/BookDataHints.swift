import Foundation

/// What the stored book data says about where to look, so a lookup repeats as little as it can.
nonisolated struct BookDataHints: Sendable, Equatable {
    /// How long a source that had nothing skips the search through the book's other editions.
    static let missLifetime: TimeInterval = 7 * 24 * 3600

    /// The page each source found the book on last time, asked first.
    var pages: [BookDataSource: String] = [:]
    /// Sources that had nothing a short while ago, so their other editions aren't searched again.
    var recentMisses: Set<BookDataSource> = []

    init(pages: [BookDataSource: String] = [:], recentMisses: Set<BookDataSource> = []) {
        self.pages = pages
        self.recentMisses = recentMisses
    }

    /// From the book's snapshots. A thorough lookup, such as a pull to refresh, forgets the misses.
    @MainActor
    init(_ snapshots: [BookDataSnapshot], thorough: Bool, now: Date = .now) {
        for snapshot in snapshots {
            if snapshot.isFound, !snapshot.sourceURL.isEmpty {
                pages[snapshot.source] = snapshot.sourceURL
            } else if !snapshot.isFound, !thorough, now.timeIntervalSince(snapshot.fetchedAt) < Self.missLifetime {
                recentMisses.insert(snapshot.source)
            }
        }
    }
}
