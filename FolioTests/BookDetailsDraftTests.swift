import Testing

@testable import Folio

@MainActor
struct BookDetailsDraftTests {
    private func book() -> Book {
        let book = Book(title: "Fourth Wing", authors: ["Rebecca Yarros"], isbn: "9781649374042")
        book.language = "en"
        return book
    }

    @Test func aBookFillsTheDraftWithEachAuthorOnce() {
        let book = Book(title: "Good Omens", authors: ["Terry Pratchett", "Neil Gaiman", "Terry Pratchett"])

        #expect(BookDetailsDraft(book).authors == "Terry Pratchett, Neil Gaiman")
    }

    @Test func authorsAreSplitOnCommasTrimmedAndListedOnce() {
        let draft = BookDetailsDraft(authors: " Terry Pratchett ,Neil Gaiman,, Terry Pratchett ")

        #expect(draft.authorList == ["Terry Pratchett", "Neil Gaiman"])
    }

    @Test func aBlankTitleCantBeSaved() {
        #expect(BookDetailsDraft(title: "  \n").problem == .missingTitle)
    }

    @Test func anEmptyIsbnIsAllowed() {
        let draft = BookDetailsDraft(title: "A", isbn: "   ")

        #expect(draft.normalizedISBN == "")
        #expect(draft.problem == nil)
    }

    @Test func anIsbn10IsStoredAsAnIsbn13() {
        #expect(BookDetailsDraft(title: "A", isbn: " 1-64937-404-6 ").normalizedISBN == "9781649374042")
    }

    @Test func aWrongCheckDigitIsAnInvalidIsbn() {
        let draft = BookDetailsDraft(title: "A", isbn: "9781649374043")

        #expect(draft.normalizedISBN == nil)
        #expect(draft.problem == .invalidISBN)
    }

    @Test func untouchedAuthorsKeepTheBooksOwnList() {
        let book = Book(title: "A", authors: ["Yarros, Rebecca"])

        #expect(!BookDetailsDraft(book).changesAuthors(of: book))
    }

    @Test func aNewIsbnNeedsNewBookData() {
        let book = book()
        var draft = BookDetailsDraft(book)
        draft.isbn = "978-1-64937-417-2"

        #expect(draft.needsNewBookData(for: book))
    }

    @Test func theSameIsbnTypedDifferentlyKeepsTheBookData() {
        let book = book()
        var draft = BookDetailsDraft(book)
        draft.isbn = "978-1-64937-404-2"

        #expect(!draft.needsNewBookData(for: book))
    }

    @Test func aRenamedBookWithAnIsbnKeepsTheBookData() {
        let book = book()
        var draft = BookDetailsDraft(book)
        draft.title = "Fourth Wing: My Copy"
        draft.authors = "R. Yarros"
        draft.language = "es"

        #expect(!draft.needsNewBookData(for: book))
    }

    @Test func aRenamedBookWithoutAnIsbnNeedsNewBookData() {
        let book = Book(title: "Fourth Wing")
        var draft = BookDetailsDraft(book)
        draft.title = "Iron Flame"

        #expect(draft.needsNewBookData(for: book))
    }

    @Test func newAuthorsOnABookWithoutAnIsbnNeedNewBookData() {
        let book = Book(title: "Fourth Wing")
        var draft = BookDetailsDraft(book)
        draft.authors = "Rebecca Yarros"

        #expect(draft.needsNewBookData(for: book))
    }

    @Test func anInvalidIsbnNeverAsksForNewBookData() {
        let book = book()
        var draft = BookDetailsDraft(book)
        draft.isbn = "123"

        #expect(!draft.needsNewBookData(for: book))
    }

    @Test func aPastedLinkGivesItsAsin() {
        #expect(BookDetailsDraft(title: "A", asin: "https://fable.co/book/unbound-by-penelope-bloom-B0F99GFWGM").normalizedASIN == "B0F99GFWGM")
    }

    @Test func aCodeThatIsntAnAsinCantBeSaved() {
        #expect(BookDetailsDraft(title: "A", asin: "1649374046").problem == .invalidASIN)
    }

    @Test func aNewAsinNeedsNewBookData() {
        let book = book()
        var draft = BookDetailsDraft(book)
        draft.asin = "B0F99GFWGM"

        #expect(draft.needsNewBookData(for: book))
    }
}
