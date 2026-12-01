import Foundation
import SwiftData

/// Adds moods to book data. It must keep describing the data stored at this version, so before a live class
/// changes in a way SwiftData can't migrate on its own, copy the class as it is now into this enum.
enum SchemaV6: VersionedSchema {
    static let versionIdentifier = Schema.Version(6, 0, 0)

    static var models: [any PersistentModel.Type] {
        [SchemaV1.Book.self, Highlight.self, Bookmark.self, ReadingSession.self, SchemaV6.BookDataSnapshot.self, ReadingDay.self]
    }

    /// `BookDataSnapshot` with moods, before the synopsis.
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
        var moods: [String] = []
        var warnings: [ContentWarning] = []
        var fetchedAt = Date()

        init(bookID: UUID, source: BookDataSource, moods: [String]) {
            self.bookID = bookID
            sourceRaw = source.rawValue
            isFound = true
            self.moods = moods
        }
    }
}
