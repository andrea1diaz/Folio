import Foundation

/// The time and pace of one book in the period.
nonisolated struct BookTime: Equatable, Sendable {
    var bookID: UUID
    var pace: BookPace
}
