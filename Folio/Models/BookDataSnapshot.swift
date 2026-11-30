import Foundation
import SwiftData

/// What one source said about a book, kept with its source and the day it was fetched. A source that had nothing is kept
/// too (`isFound` false), so the screen can say when it was checked.
/// Linked to a book by id, and every property has a default so the store can sync through CloudKit later.
@Model
final class BookDataSnapshot {
    var id = UUID()
    var bookID = UUID()
    var sourceRaw = BookDataSource.fable.rawValue
    var sourceURL = ""
    var isFound = false
    /// Out of 5.
    var score: Double?
    var ratingsCount: Int?
    var spice = ""
    var spiceDetail = ""
    var synopsis = ""
    var tags: [String] = []
    var moods: [String] = []
    var warnings: [ContentWarning] = []
    var fetchedAt = Date()

    var source: BookDataSource {
        BookDataSource(rawValue: sourceRaw) ?? .fable
    }

    init(bookID: UUID, source: BookDataSource, data: FetchedBookData?, fetchedAt: Date = .now) {
        self.bookID = bookID
        sourceRaw = source.rawValue
        self.fetchedAt = fetchedAt
        guard let data else { return }
        isFound = true
        sourceURL = data.sourceURL
        score = data.score
        ratingsCount = data.ratingsCount
        spice = data.spice
        spiceDetail = data.spiceDetail
        synopsis = data.synopsis
        tags = data.tags
        moods = data.moods
        warnings = data.warnings
    }
}
