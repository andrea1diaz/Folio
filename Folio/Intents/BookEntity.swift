import AppIntents
import SwiftData

/// A book Siri and Shortcuts can name.
struct BookEntity: AppEntity {
    static let typeDisplayRepresentation: TypeDisplayRepresentation = "Book"
    static let defaultQuery = BookEntityQuery()

    let id: UUID
    let title: String

    var displayRepresentation: DisplayRepresentation { DisplayRepresentation(title: "\(title)") }

    @MainActor
    init(_ book: Book) {
        id = book.id
        title = book.title
    }
}

struct BookEntityQuery: EntityStringQuery {
    @MainActor
    func entities(for identifiers: [UUID]) async throws -> [BookEntity] {
        let context = AppModelContainer.shared.mainContext
        return identifiers.compactMap { BookLookup.book(id: $0, context: context) }.map(BookEntity.init)
    }

    @MainActor
    func suggestedEntities() async throws -> [BookEntity] {
        BookLookup.recent(context: AppModelContainer.shared.mainContext).map(BookEntity.init)
    }

    @MainActor
    func entities(matching string: String) async throws -> [BookEntity] {
        BookLookup.books(titled: string, context: AppModelContainer.shared.mainContext).map(BookEntity.init)
    }
}
