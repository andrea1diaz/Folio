import SwiftData

/// Adds reading days. It must keep describing the data stored at this version, so before a live class
/// changes in a way SwiftData can't migrate on its own, copy the class as it is now into this enum.
/// `BookDataSnapshot` is stored as it was in V4, so it reuses that copy instead of making its own.
enum SchemaV5: VersionedSchema {
    static let versionIdentifier = Schema.Version(5, 0, 0)

    static var models: [any PersistentModel.Type] {
        [SchemaV1.Book.self, Highlight.self, Bookmark.self, ReadingSession.self, SchemaV4.BookDataSnapshot.self, ReadingDay.self]
    }
}
