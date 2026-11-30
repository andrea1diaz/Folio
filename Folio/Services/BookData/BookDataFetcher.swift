import Foundation

/// Asks every source about a book at once.
nonisolated struct BookDataFetcher: Sendable {
    let client: any HTTPClient
    let tokens: any TokenStore

    init(client: any HTTPClient = URLSessionClient(), tokens: any TokenStore = KeychainTokenStore.hardcover) {
        self.client = client
        self.tokens = tokens
    }

    /// Only the ISBN leaves the device, or the title and author to Open Library's search when the book has no ISBN.
    @concurrent func fetch(_ query: BookQuery) async -> [BookDataSource: BookDataOutcome] {
        var query = query
        if query.isbn.isEmpty {
            switch await OpenLibrarySearch(client: client).findISBN(title: query.title, authors: query.authors) {
            case .found(let isbn): query.isbn = isbn
            case .none: break
            case .failed: return Dictionary(uniqueKeysWithValues: BookDataSource.allCases.map { ($0, BookDataOutcome.failed) })
            }
        }
        let found = query
        return await withTaskGroup(of: (BookDataSource, BookDataOutcome).self) { group in
            for source in BookDataSource.allCases {
                group.addTask { (source, await fetch(found, from: source)) }
            }
            return await group.reduce(into: [:]) { $0[$1.0] = $1.1 }
        }
    }

    private func fetch(_ query: BookQuery, from source: BookDataSource) async -> BookDataOutcome {
        switch source {
        case .fable: await FableProvider(client: client).fetch(query)
        case .hardcover: await HardcoverProvider(client: client, tokens: tokens).fetch(query)
        }
    }
}
