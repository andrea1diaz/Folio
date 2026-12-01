import Foundation
import SwiftData

/// The store as it was when versioning started: books only. It must keep describing the data stored
/// before highlights and bookmarks existed, so before `Book` changes in a way SwiftData can't migrate on
/// its own, copy the class as it is now into this enum.
enum SchemaV1: VersionedSchema {
    static let versionIdentifier = Schema.Version(1, 0, 0)

    static var models: [any PersistentModel.Type] {
        [SchemaV1.Book.self]
    }

    /// `Book` before the edited title flag, also used by `SchemaV2` to `SchemaV7`.
    @Model
    final class Book {
        var id = UUID()
        var title = ""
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
