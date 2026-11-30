import SwiftData

/// Adds the synopsis to book data. While it is the latest version it names the live model classes;
/// before a change that SwiftData can't migrate on its own, copy each changed class into this
/// enum as it is now, so this version keeps describing the stored data.
enum SchemaV7: VersionedSchema {
    static let versionIdentifier = Schema.Version(7, 0, 0)

    static var models: [any PersistentModel.Type] {
        [Book.self, Highlight.self, Bookmark.self, ReadingSession.self, BookDataSnapshot.self, ReadingDay.self]
    }
}
