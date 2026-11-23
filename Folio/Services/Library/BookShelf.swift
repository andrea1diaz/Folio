import Foundation

/// A titled group of books on the library screen. A grid shelf wraps, a row shelf scrolls sideways.
struct BookShelf: Identifiable {
    let id: String
    /// Nil for a section's own grid, where the screen's title already says what it is.
    let title: String?
    let books: [Book]
    let isGrid: Bool
    /// True when the shelf is cut short and there are more books to see.
    var hasMore = false

    var count: Int { books.count }

    private static let recentLimit = 12

    /// The shelves for a section, a search, a sort and a filter. The whole library with none of those shows
    /// "Currently reading", "Recently added" and "Finished" as rows, everything else one grid.
    /// `featured` is a book the screen already shows above, so the reading row leaves it out.
    static func make(
        from books: [Book], section: LibrarySection, search: String, sort: LibrarySort = .recommended, filter: LibraryFilter = LibraryFilter(),
        facts: LibraryFacts = .empty, featured: Book? = nil
    ) -> [BookShelf] {
        let query = search.trimmingCharacters(in: .whitespacesAndNewlines)
        let matching = books.filter {
            (query.isEmpty || $0.matches(query)) && (section.status == nil || $0.status == section.status) && filter.matches(facts.traits[$0.id])
        }

        if query.isEmpty, sort == .recommended, !filter.isActive, section.status == nil {
            return rows(from: matching, featuredID: featured?.id)
        }
        guard !matching.isEmpty else { return [] }

        let order = sort == .recommended && section == .reading ? .lastOpened : sort
        let title: String? = !query.isEmpty ? "Results" : section.status == nil ? "All books" : nil
        return [BookShelf(id: query.isEmpty ? section.id : "results", title: title, books: sorted(matching, by: order, facts: facts), isGrid: true)]
    }

    private static func rows(from books: [Book], featuredID: UUID?) -> [BookShelf] {
        let newestFirst = sorted(books, by: .added, facts: .empty)
        let reading = sorted(books.filter { $0.status == .reading && $0.id != featuredID }, by: .lastOpened, facts: .empty)
        let rows = [
            BookShelf(id: "reading", title: "Currently reading", books: reading, isGrid: false),
            BookShelf(
                id: "recent", title: "Recently added", books: Array(newestFirst.prefix(recentLimit)), isGrid: false,
                hasMore: newestFirst.count > recentLimit),
            BookShelf(id: "finished", title: "Finished", books: newestFirst.filter { $0.status == .finished }, isGrid: false),
        ]
        return rows.filter { !$0.books.isEmpty }
    }

    private static func sorted(_ books: [Book], by sort: LibrarySort, facts: LibraryFacts) -> [Book] {
        switch sort {
        case .recommended, .added:
            return books.sorted { $0.addedAt > $1.addedAt }
        case .lastOpened:
            return books.sorted {
                guard let first = $0.lastOpenedAt else { return $1.lastOpenedAt == nil && $0.addedAt > $1.addedAt }
                guard let second = $1.lastOpenedAt else { return true }
                return first > second
            }
        case .title:
            return books.sorted { $0.title.localizedStandardCompare($1.title) == .orderedAscending }
        case .author:
            return books.sorted {
                let order = $0.authorLine.localizedStandardCompare($1.authorLine)
                return order == .orderedSame ? $0.title.localizedStandardCompare($1.title) == .orderedAscending : order == .orderedAscending
            }
        case .rating:
            return books.sorted {
                let first = facts.ratings[$0.id] ?? 0
                let second = facts.ratings[$1.id] ?? 0
                return first == second ? $0.addedAt > $1.addedAt : first > second
            }
        }
    }
}

extension Book {
    fileprivate func matches(_ query: String) -> Bool {
        title.localizedStandardContains(query) || authors.contains { $0.localizedStandardContains(query) }
    }
}
