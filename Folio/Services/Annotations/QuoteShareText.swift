import Foundation

/// A passage to share, with the book and chapter it comes from. The private comment is never part of it.
enum QuoteShareText {
    static func make(quote: String, bookTitle: String, authors: String, chapter: String) -> String {
        let book = authors.isEmpty ? bookTitle : "\(bookTitle) by \(authors)"
        let source = [book, chapter].filter { !$0.isEmpty }.joined(separator: ", ")
        return source.isEmpty ? "“\(quote)”" : "“\(quote)”\n\n\(source)"
    }
}
