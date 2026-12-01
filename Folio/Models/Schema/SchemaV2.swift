import SwiftData

/// Adds highlights and bookmarks. It must keep describing the data stored at this version, so before
/// `Book`, `Highlight` or `Bookmark` change in a way SwiftData can't migrate on its own, copy the class
/// as it is now into this enum.
enum SchemaV2: VersionedSchema {
    static let versionIdentifier = Schema.Version(2, 0, 0)

    static var models: [any PersistentModel.Type] {
        [SchemaV1.Book.self, Highlight.self, Bookmark.self]
    }
}
