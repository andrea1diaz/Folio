import Foundation

/// Where the reader is right now, as plain values.
struct ReaderLocation: Equatable {
    let locatorJSON: String
    let href: String
    let title: String?
    /// 0 to 1 through the book.
    let position: Double
}
