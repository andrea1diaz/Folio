import Foundation

/// One day of reading in one book, as plain values.
nonisolated struct DayRecord: Equatable, Sendable {
    var bookID: UUID
    var day: Date
    var seconds: Int
    var pages: Int
    var progress: Double
}
