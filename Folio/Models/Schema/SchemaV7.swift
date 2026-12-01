import SwiftData

/// Adds the synopsis to book data. It must keep describing the data stored at this version, so before a live class
/// changes in a way SwiftData can't migrate on its own, copy the class as it is now into this enum.
enum SchemaV7: VersionedSchema {
    static let versionIdentifier = Schema.Version(7, 0, 0)

    static var models: [any PersistentModel.Type] {
        [SchemaV1.Book.self, Highlight.self, Bookmark.self, ReadingSession.self, BookDataSnapshot.self, ReadingDay.self]
    }
}
