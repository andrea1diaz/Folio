import SwiftData

/// Every version of the store, oldest first, and how to move between them. The last schema is
/// the one the app opens with.
enum FolioMigrationPlan: SchemaMigrationPlan {
    static var schemas: [any VersionedSchema.Type] {
        [SchemaV1.self]
    }

    static var stages: [MigrationStage] {
        []
    }
}
