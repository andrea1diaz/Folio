import Testing

@testable import Folio

@MainActor
struct QuoteShareTextTests {
    @Test func theQuoteComesWithItsBookAuthorAndChapter() {
        let text = QuoteShareText.make(quote: "Hello", bookTitle: "The Book", authors: "Jane Author", chapter: "One")
        #expect(text == "“Hello”\n\nThe Book by Jane Author, One")
    }

    @Test func missingPartsAreLeftOut() {
        #expect(QuoteShareText.make(quote: "Hello", bookTitle: "The Book", authors: "", chapter: "") == "“Hello”\n\nThe Book")
        #expect(QuoteShareText.make(quote: "Hello", bookTitle: "", authors: "", chapter: "") == "“Hello”")
    }
}
