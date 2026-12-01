import Foundation

/// Asks every source about a book at once.
nonisolated struct BookDataFetcher: Sendable {
    let client: any HTTPClient
    let tokens: any TokenStore

    init(client: any HTTPClient = URLSessionClient(), tokens: any TokenStore = KeychainTokenStore.hardcover) {
        self.client = client
        self.tokens = tokens
    }

    /// How many other editions are tried on Fable, each one a page request.
    static let otherEditionLimit = 4
    /// How many other editions Hardcover gets, all in one request.
    static let hardcoverEditionLimit = 10

    /// Only the ISBN and the Kindle ASIN leave the device, or the title and author to Open Library's search when the book
    /// has no ISBN or a source has nothing for it. The hints send each source to the page it found the book on before, and
    /// skip the other editions for a source that had nothing a short while ago.
    @concurrent func fetch(_ query: BookQuery, hints: BookDataHints = BookDataHints()) async -> [BookDataSource: BookDataOutcome] {
        var query = query
        var editions: [String]?
        if query.isbn.isEmpty {
            switch await OpenLibrarySearch(client: client).findISBNs(title: query.title, authors: query.authors) {
            case .found(let isbns):
                query.isbn = isbns[0]
                editions = isbns
            case .none: editions = []
            case .failed: return Dictionary(uniqueKeysWithValues: BookDataSource.allCases.map { ($0, BookDataOutcome.failed) })
            }
        }
        let found = query
        var results = await withTaskGroup(of: (BookDataSource, BookDataOutcome).self) { group in
            for source in BookDataSource.allCases {
                group.addTask { (source, await fetch(found, from: source, page: hints.pages[source])) }
            }
            return await group.reduce(into: [:]) { $0[$1.0] = $1.1 }
        }
        let missing = BookDataSource.allCases.filter { results[$0] == .notFound && !hints.recentMisses.contains($0) }
        guard !missing.isEmpty, let others = await otherEditions(of: found, known: editions) else { return results }
        let recovered = await withTaskGroup(of: (BookDataSource, BookDataOutcome?).self) { group in
            for source in missing {
                group.addTask { (source, await fromOtherEdition(of: found, editions: others, source: source)) }
            }
            return await group.reduce(into: [:]) { $0[$1.0] = $1.1 }
        }
        for case (let source, let outcome?) in recovered { results[source] = outcome }
        return results
    }

    /// The book's editions other than the one asked about, from the search already made or a new one.
    private func otherEditions(of query: BookQuery, known: [String]?) async -> [String]? {
        if let known { return known.filter { $0 != query.isbn } }
        guard !query.title.isEmpty,
            case .found(let isbns) = await OpenLibrarySearch(client: client).findISBNs(title: query.title, authors: query.authors)
        else { return nil }
        return isbns.filter { $0 != query.isbn }
    }

    /// Fable and Hardcover sometimes list a book only under another printing's ISBN, so its other editions are tried: one
    /// page at a time on Fable, all at once on Hardcover. Nil when none of them is there or a request fails, so the source's
    /// first answer stands.
    private func fromOtherEdition(of query: BookQuery, editions: [String], source: BookDataSource) async -> BookDataOutcome? {
        switch source {
        case .fable:
            for isbn in editions.prefix(Self.otherEditionLimit) {
                let outcome = await FableProvider(client: client).fetch(BookQuery(title: query.title, authors: query.authors, isbn: isbn))
                if case .found = outcome { return outcome }
                if outcome != .notFound { return nil }
            }
            return nil
        case .hardcover:
            let outcome = await HardcoverProvider(client: client, tokens: tokens).fetch(query, isbns: Array(editions.prefix(Self.hardcoverEditionLimit)))
            if case .found = outcome { return outcome }
            return nil
        }
    }

    private func fetch(_ query: BookQuery, from source: BookDataSource, page: String?) async -> BookDataOutcome {
        switch source {
        case .fable: await FableProvider(client: client).fetch(query, page: page)
        case .hardcover: await HardcoverProvider(client: client, tokens: tokens).fetch(query, page: page)
        }
    }
}
