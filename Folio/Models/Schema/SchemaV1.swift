import SwiftData

/// The store as it was when versioning started: books only. It must keep describing the data stored
/// before highlights and bookmarks existed, so before `Book` changes in a way SwiftData can't migrate on
/// its own, copy the class as it is now into this enum.
enum SchemaV1: VersionedSchema {
    static let versionIdentifier = Schema.Version(1, 0, 0)

    static var models: [any PersistentModel.Type] {
        [Book.self]
    }
}
