import Foundation

/// What one source knows about a book, as plain values that can leave a background task.
nonisolated struct FetchedBookData: Equatable, Sendable {
    var sourceURL = ""
    /// Out of 5.
    var score: Double?
    var ratingsCount: Int?
    /// The spice label such as "Spicy", empty when the source has none.
    var spice = ""
    var spiceDetail = ""
    /// The book's description, paragraphs split by a blank line.
    var synopsis = ""
    var tags: [String] = []
    var moods: [String] = []
    var warnings: [ContentWarning] = []
    /// The title the source gave for the book it matched, not stored.
    var matchedTitle = ""

    var isEmpty: Bool {
        score == nil && spice.isEmpty && synopsis.isEmpty && tags.isEmpty && moods.isEmpty && warnings.isEmpty
    }
}

/// How asking one source went.
nonisolated enum BookDataOutcome: Equatable, Sendable {
    case found(FetchedBookData)
    case notFound
    /// The source needs a token the person hasn't entered.
    case needsToken
    /// A token is saved but the source refused it.
    case tokenRejected
    /// The source couldn't be reached or answered something unreadable, nothing is stored.
    case failed
}

/// What is known about a book before looking it up.
nonisolated struct BookQuery: Sendable, Equatable {
    var title: String
    var authors: [String]
    var isbn: String
    /// The Kindle ASIN, tried on Fable when the ISBN isn't there.
    var asin = ""
}

extension BookQuery {
    @MainActor
    init(_ book: Book) {
        self.init(title: book.title, authors: book.authors, isbn: book.isbn, asin: book.asin)
    }
}
