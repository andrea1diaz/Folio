import Foundation
import SwiftData

/// A saved page in a book. Every property has a default so the store can sync through CloudKit later.
@Model
final class Bookmark {
    var id = UUID()
    /// The book it belongs to. Linked by id so saving a bookmark never touches the `Book`.
    var bookID = UUID()
    var locatorJSON = ""
    var chapterTitle = ""
    /// 0 to 1 through the book, for reading order.
    var position = 0.0
    var createdAt = Date()

    init(
        id: UUID = UUID(), bookID: UUID, locatorJSON: String, chapterTitle: String, position: Double,
        createdAt: Date = .now
    ) {
        self.id = id
        self.bookID = bookID
        self.locatorJSON = locatorJSON
        self.chapterTitle = chapterTitle
        self.position = position
        self.createdAt = createdAt
    }
}
