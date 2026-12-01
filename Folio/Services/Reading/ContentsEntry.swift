import Foundation

struct ContentsEntry: Identifiable, Equatable, Sendable {
    let id: Int
    let title: String
    let depth: Int
    /// The chapter file, to mark the entry being read.
    let href: String
    let locatorJSON: String
    /// Where the chapter file starts, 0 to 1 through the book, when the book knows its positions.
    var position: Double? = nil
}
