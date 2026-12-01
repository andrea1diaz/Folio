import Foundation
import SwiftData

/// Adds book data snapshots. It must keep describing the data stored at this version, so before a live
/// class changes in a way SwiftData can't migrate on its own, copy the class as it is now into this enum.
enum SchemaV4: VersionedSchema {
    static let versionIdentifier = Schema.Version(4, 0, 0)

    static var models: [any PersistentModel.Type] {
        [SchemaV1.Book.self, Highlight.self, Bookmark.self, ReadingSession.self, SchemaV4.BookDataSnapshot.self]
    }

    /// `BookDataSnapshot` before moods, also used by `SchemaV5`.
    @Model
    final class BookDataSnapshot {
        var id = UUID()
        var bookID = UUID()
        var sourceRaw = BookDataSource.fable.rawValue
        var sourceURL = ""
        var isFound = false
        var score: Double?
        var ratingsCount: Int?
        var spice = ""
        var spiceDetail = ""
        var tags: [String] = []
        var warnings: [ContentWarning] = []
        var fetchedAt = Date()

        init(bookID: UUID, source: BookDataSource, tags: [String]) {
            self.bookID = bookID
            sourceRaw = source.rawValue
            isFound = true
            self.tags = tags
        }
    }
}
