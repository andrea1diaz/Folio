import Foundation

/// Asks every source about a book at once.
nonisolated struct BookDataFetcher: Sendable {
    let client: any HTTPClient
    let tokens: any TokenStore

    init(client: any HTTPClient = URLSessionClient(), tokens: any TokenStore = KeychainTokenStore.hardcover) {
        self.client = client
        self.tokens = tokens
    }

    /// Only the ISBN, or the title and author when there is no ISBN, leave the device.
    @concurrent func fetch(_ query: BookQuery) async -> [BookDataSource: BookDataOutcome] {
        let openLibrary = OpenLibraryProvider(client: client)
        var query = query
        if query.isbn.isEmpty {
            switch await openLibrary.findISBN(title: query.title, authors: query.authors) {
            case .found(let isbn): query.isbn = isbn
            case .none: break
            case .failed: return Dictionary(uniqueKeysWithValues: BookDataSource.allCases.map { ($0, BookDataOutcome.failed) })
            }
        }
        async let fable = FableProvider(client: client).fetch(query)
        async let hardcover = HardcoverProvider(client: client, tokens: tokens).fetch(query)
        async let subjects = openLibrary.fetch(query)
        return await [.fable: fable, .hardcover: hardcover, .openLibrary: subjects]
    }
}
