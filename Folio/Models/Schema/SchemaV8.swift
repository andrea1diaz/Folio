import Foundation
import SwiftData

/// Marks a title the person typed. It must keep describing the data stored at this version, so before a live class
/// changes in a way SwiftData can't migrate on its own, copy the class as it is now into this enum.
enum SchemaV8: VersionedSchema {
    static let versionIdentifier = Schema.Version(8, 0, 0)

    static var models: [any PersistentModel.Type] {
        [SchemaV8.Book.self, Highlight.self, Bookmark.self, ReadingSession.self, BookDataSnapshot.self, ReadingDay.self]
    }

    /// `Book` with the edited title flag, before the ASIN.
    @Model
    final class Book {
        var id = UUID()
        var title = ""
        var titleEdited = false
        var authors: [String] = []
        var language = ""
        var isbn = ""
        var fileName = ""
        var contentHash = ""
        var coverFileName = ""
        var accentRGB: Int?
        var addedAt = Date()
        var lastOpenedAt: Date?
        var statusRaw = ReadingStatus.unread.rawValue
        var progress = 0.0
        var lastLocatorJSON = ""

        init(title: String) {
            self.title = title
        }
    }
}
