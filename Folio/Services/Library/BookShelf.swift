import Foundation

/// A titled group of books on the library screen. A grid shelf wraps, a row shelf scrolls sideways.
struct BookShelf: Identifiable {
    let id: String
    let title: String
    let books: [Book]
    let isGrid: Bool

    private static let recentLimit = 12

    /// The shelves for a section and a search. The whole library with no search shows
    /// "Currently reading", "Recently added" and "Finished" as rows, everything else one grid.
    static func make(from books: [Book], section: LibrarySection, search: String) -> [BookShelf] {
        let query = search.trimmingCharacters(in: .whitespacesAndNewlines)
        let matching = query.isEmpty ? books : books.filter { $0.matches(query) }
        let newestFirst = matching.sorted { $0.addedAt > $1.addedAt }

        if !query.isEmpty {
            return newestFirst.isEmpty ? [] : [BookShelf(id: "results", title: "Results", books: newestFirst, isGrid: true)]
        }
        if let status = section.status {
            let ofStatus = newestFirst.filter { $0.status == status }
            return ofStatus.isEmpty ? [] : [BookShelf(id: section.id, title: section.title, books: ofStatus, isGrid: true)]
        }

        let rows = [
            BookShelf(id: "reading", title: "Currently reading", books: newestFirst.filter { $0.status == .reading }, isGrid: false),
            BookShelf(id: "recent", title: "Recently added", books: Array(newestFirst.prefix(recentLimit)), isGrid: false),
            BookShelf(id: "finished", title: "Finished", books: newestFirst.filter { $0.status == .finished }, isGrid: false),
        ]
        return rows.filter { !$0.books.isEmpty }
    }
}

extension Book {
    fileprivate func matches(_ query: String) -> Bool {
        title.localizedStandardContains(query) || authors.contains { $0.localizedStandardContains(query) }
    }
}
