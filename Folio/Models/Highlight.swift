import Foundation
import SwiftData

/// A passage the person marked in a book. Every property has a default so the store can sync through CloudKit later.
@Model
final class Highlight {
    var id = UUID()
    /// The book it belongs to. Linked by id so saving a highlight never touches the `Book`.
    var bookID = UUID()
    /// Where it is, as a Readium locator kept as JSON so the engine stays swappable.
    var locatorJSON = ""
    /// The marked text, kept on the device only.
    var quote = ""
    var chapterTitle = ""
    var colorRaw = HighlightColor.violet.rawValue
    /// The person's private comment, empty when there is none.
    var comment = ""
    /// 0 to 1 through the book, for reading order.
    var position = 0.0
    var createdAt = Date()

    var color: HighlightColor {
        get { HighlightColor(rawValue: colorRaw) ?? .violet }
        set { colorRaw = newValue.rawValue }
    }

    init(
        id: UUID = UUID(), bookID: UUID, locatorJSON: String, quote: String, chapterTitle: String,
        color: HighlightColor, comment: String = "", position: Double, createdAt: Date = .now
    ) {
        self.id = id
        self.bookID = bookID
        self.locatorJSON = locatorJSON
        self.quote = quote
        self.chapterTitle = chapterTitle
        self.colorRaw = color.rawValue
        self.comment = comment
        self.position = position
        self.createdAt = createdAt
    }
}
