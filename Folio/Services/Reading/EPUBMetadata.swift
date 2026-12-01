import Foundation

/// What the import needs from an EPUB, as plain values so no Readium type leaves `Services/Reading`.
struct EPUBMetadata: Sendable {
    var title: String
    var authors: [String]
    var language: String
    var isbn: String
    var asin: String
    /// The cover as JPEG, nil when the book has none.
    var coverJPEG: Data?
}
