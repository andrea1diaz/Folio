import Foundation

/// Asks the sources about a book at once, every source or only the ones named.
nonisolated struct BookDataFetcher: Sendable {
    let client: any HTTPClient
    let tokens: any TokenStore

    init(client: any HTTPClient = URLSessionClient(), tokens: any TokenStore = KeychainTokenStore.hardcover) {
        self.client = client
        self.tokens = tokens
    }

    /// Only the ISBN, or the title and author when there is no ISBN, leave the device.
    @concurrent func fetch(
        _ query: BookQuery, from sources: Set<BookDataSource> = Set(BookDataSource.allCases)
    ) async -> [BookDataSource: BookDataOutcome] {
        var query = query
        if query.isbn.isEmpty {
            switch await OpenLibraryProvider(client: client).findISBN(title: query.title, authors: query.authors) {
            case .found(let isbn): query.isbn = isbn
            case .none: break
            case .failed: return Dictionary(uniqueKeysWithValues: sources.map { ($0, BookDataOutcome.failed) })
            }
        }
        let found = query
        return await withTaskGroup(of: (BookDataSource, BookDataOutcome).self) { group in
            for source in sources {
                group.addTask { (source, await fetch(found, from: source)) }
            }
            return await group.reduce(into: [:]) { $0[$1.0] = $1.1 }
        }
    }

    private func fetch(_ query: BookQuery, from source: BookDataSource) async -> BookDataOutcome {
        switch source {
        case .fable: await FableProvider(client: client).fetch(query)
        case .hardcover: await HardcoverProvider(client: client, tokens: tokens).fetch(query)
        case .openLibrary: await OpenLibraryProvider(client: client).fetch(query)
        }
    }
}
