import Foundation

/// What was just deleted, with every field, so undo can bring it back with the same id.
enum DeletedAnnotation {
    case highlight(
        id: UUID, locatorJSON: String, quote: String, chapterTitle: String, color: HighlightColor, comment: String, position: Double, createdAt: Date)
    case bookmark(id: UUID, locatorJSON: String, chapterTitle: String, position: Double, createdAt: Date)

    var message: String {
        switch self {
        case .highlight: "Highlight deleted"
        case .bookmark: "Bookmark removed"
        }
    }
}
