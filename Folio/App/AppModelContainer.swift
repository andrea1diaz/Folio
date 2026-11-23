import Foundation
import SwiftData

/// The one store the app shares, opened at the latest version of `FolioMigrationPlan`. Opening it
/// with fewer models would let SwiftData try to migrate it to that smaller schema.
enum AppModelContainer {
    static let schema = Schema(versionedSchema: SchemaV3.self)

    static let shared: ModelContainer = {
        do {
            return try make()
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()

    /// The app's store by default; tests and previews pass their own configuration.
    static func make(inMemory: Bool = false) throws -> ModelContainer {
        let config = ModelConfiguration(schema: schema, isStoredInMemoryOnly: inMemory)
        return try ModelContainer(for: schema, migrationPlan: FolioMigrationPlan.self, configurations: [config])
    }
}
