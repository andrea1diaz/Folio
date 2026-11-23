import Foundation
import SwiftData

/// One read-through of a book: when it started and finished, and what the person thought of it.
/// Every property has a default so the store can sync through CloudKit later.
@Model
final class ReadingSession {
    var id = UUID()
    /// The book it belongs to. Linked by id so saving a session never touches the `Book`.
    var bookID = UUID()
    /// Nil when the start wasn't seen, for a book marked finished by hand.
    var startedAt: Date?
    /// Nil while the book is being read.
    var finishedAt: Date?
    /// Half stars, 1 to 10, 0 when the person didn't rate it. Stored as a whole number so the schema stays as it was.
    var rating = 0
    /// The person's private review, empty when there is none.
    var review = ""

    var isOpen: Bool { finishedAt == nil }

    /// The rating in stars, 0.5 to 5.
    var stars: Double { Double(rating) / 2 }

    init(bookID: UUID, startedAt: Date? = nil, finishedAt: Date? = nil, stars: Double = 0, review: String = "") {
        self.bookID = bookID
        self.startedAt = startedAt
        self.finishedAt = finishedAt
        rating = Int((stars * 2).rounded())
        self.review = review
    }
}
