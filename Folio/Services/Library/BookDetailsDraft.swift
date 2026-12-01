import Foundation

/// The editable details of a book as the person types them: the title, the authors separated by commas, the ISBN, the
/// Kindle ASIN and the language code.
struct BookDetailsDraft: Equatable {
    var title: String
    var authors: String
    var isbn: String
    var asin: String
    var language: String

    init(title: String = "", authors: String = "", isbn: String = "", asin: String = "", language: String = "") {
        self.title = title
        self.authors = authors
        self.isbn = isbn
        self.asin = asin
        self.language = language
    }

    init(_ book: Book) {
        self.init(title: book.title, authors: book.authorLine, isbn: book.isbn, asin: book.asin, language: book.language)
    }

    var trimmedTitle: String { title.trimmingCharacters(in: .whitespacesAndNewlines) }

    var trimmedAuthors: String { authors.trimmingCharacters(in: .whitespacesAndNewlines) }

    /// Each name once, in the order typed.
    var authorList: [String] {
        var seen = Set<String>()
        return authors.split(separator: ",")
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty && seen.insert($0).inserted }
    }

    /// The ISBN-13 to store, empty when the field is blank, nil when it isn't a valid ISBN-10 or ISBN-13.
    var normalizedISBN: String? {
        let trimmed = isbn.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? "" : ISBN.normalized(from: trimmed)
    }

    /// The ASIN to store, found in a pasted Amazon or Fable link too, empty when the field is blank, nil when there is none.
    var normalizedASIN: String? {
        let trimmed = asin.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? "" : ASIN.normalized(from: trimmed)
    }

    /// What keeps the draft from being saved, nil when it can be.
    var problem: Problem? {
        if trimmedTitle.isEmpty { return .missingTitle }
        if normalizedISBN == nil { return .invalidISBN }
        if normalizedASIN == nil { return .invalidASIN }
        return nil
    }

    enum Problem: Equatable {
        case missingTitle
        case invalidISBN
        case invalidASIN

        var message: String {
            switch self {
            case .missingTitle: "A book needs a title."
            case .invalidISBN: "That ISBN doesn't look right. Check the 10 or 13 digits."
            case .invalidASIN: "That ASIN doesn't look right. It has 10 letters and digits and starts with B."
            }
        }
    }

    /// The authors text was changed, so the list is rewritten. Untouched, the book keeps its own list, even names with a comma.
    func changesAuthors(of book: Book) -> Bool {
        trimmedAuthors != book.authorLine
    }

    /// Book data is looked up by ISBN and ASIN, or by title and authors when there is no ISBN, so a change to what the
    /// lookup uses makes the stored data stale.
    func needsNewBookData(for book: Book) -> Bool {
        guard let isbn = normalizedISBN, let asin = normalizedASIN else { return false }
        if isbn != book.isbn || asin != book.asin { return true }
        return isbn.isEmpty && (trimmedTitle != book.title || changesAuthors(of: book))
    }
}
