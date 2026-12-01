import Foundation

struct SearchHit: Identifiable, Equatable, Sendable {
    let id: Int
    let chapter: String
    let before: String
    let match: String
    let after: String
    let locatorJSON: String
    /// 0 to 1 through the book, when the match knows it.
    var position: Double? = nil
}
