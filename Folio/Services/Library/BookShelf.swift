import Foundation

/// A titled group of books on the library screen. A grid shelf wraps, a row shelf scrolls sideways.
struct BookShelf: Identifiable {
    let id: String
    /// Nil for a section's own grid, where the screen's title already says what it is.
    let title: String?
    let books: [Book]
    let isGrid: Bool
    /// How many books the shelf holds in all, more than `books` when a row is cut short.
    var total: Int
    /// A line under the title saying what puts a book on this shelf.
    var note: String?

    init(id: String, title: String?, books: [Book], isGrid: Bool, total: Int? = nil, note: String? = nil) {
        self.id = id
        self.title = title
        self.books = books
        self.isGrid = isGrid
        self.total = total ?? books.count
        self.note = note
    }

    var count: Int { books.count }
    /// True when the shelf is cut short and there are more books to see.
    var hasMore: Bool { total > books.count }

    /// "12 books", after what puts a book on the shelf when it says.
    var countLine: String {
        let count = "\(total) \(total == 1 ? "book" : "books")"
        return note.map { "\($0), \(count)" } ?? count
    }

    private static let rowLimit = 12
    private static let newDays = 14

    /// The shelves for a section, a search, a sort and a filter. The whole library with none of those shows "New",
    /// "Recently added" and "Finished" as rows, everything else one grid. `featured` is the book the screen shows above
    /// the shelves with the other books in progress, so the reading row only shows when there is none. `focus` is the
    /// id of a row opened whole, shown as a grid with its title.
    static func make(
        from books: [Book], section: LibrarySection, search: String, sort: LibrarySort = .recommended, filter: LibraryFilter = LibraryFilter(),
        facts: LibraryFacts = .empty, featured: Book? = nil, focus: String? = nil, now: Date = .now, calendar: Calendar = .current
    ) -> [BookShelf] {
        let query = search.trimmingCharacters(in: .whitespacesAndNewlines)
        let matching = books.filter {
            (query.isEmpty || $0.matches(query)) && (section.status == nil || $0.status == section.status) && filter.matches(facts.traits[$0.id])
        }

        if query.isEmpty, sort == .recommended, !filter.isActive, section.status == nil {
            let rows = rows(from: matching, featuredID: featured?.id, now: now, calendar: calendar)
            if let focus {
                return rows.filter { $0.id == focus }.map { BookShelf(id: $0.id, title: $0.title, books: $0.books, isGrid: true, note: $0.note) }
            }
            return rows.map { row in
                BookShelf(id: row.id, title: row.title, books: Array(row.books.prefix(rowLimit)), isGrid: false, total: row.books.count, note: row.note)
            }
        }
        guard !matching.isEmpty else { return [] }

        let order = sort == .recommended && section == .reading ? .lastOpened : sort
        let title: String? = !query.isEmpty ? "Results" : section.status == nil ? "All books" : nil
        return [BookShelf(id: query.isEmpty ? section.id : "results", title: title, books: sorted(matching, by: order, facts: facts), isGrid: true)]
    }

    /// The other books in progress, last opened first, for the strip under the featured book.
    static func alsoReading(from books: [Book], featured: Book?) -> [Book] {
        sorted(books.filter { $0.status == .reading && $0.id != featured?.id }, by: .lastOpened, facts: .empty)
    }

    /// Every row whole, the ones with no books left out. "Recently added" is left out too when "New" already holds what it would show.
    private static func rows(from books: [Book], featuredID: UUID?, now: Date, calendar: Calendar) -> [BookShelf] {
        let newestFirst = sorted(books, by: .added, facts: .empty)
        let cutoff = calendar.date(byAdding: .day, value: -newDays, to: now) ?? now
        let new = newestFirst.filter { $0.addedAt >= cutoff }
        let newIDs = Set(new.map(\.id))
        let recentRepeatsNew = newestFirst.prefix(rowLimit).allSatisfy { newIDs.contains($0.id) }
        var rows: [BookShelf] = []
        if featuredID == nil {
            rows.append(BookShelf(id: "reading", title: "Currently reading", books: alsoReading(from: books, featured: nil), isGrid: false))
        }
        rows.append(BookShelf(id: "new", title: "New", books: new, isGrid: false, note: "Added in the last two weeks"))
        if !recentRepeatsNew { rows.append(BookShelf(id: "recent", title: "Recently added", books: newestFirst, isGrid: false)) }
        rows.append(BookShelf(id: "finished", title: "Finished", books: newestFirst.filter { $0.status == .finished }, isGrid: false))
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
