import Foundation
import SwiftData

/// The time and pages read in one book on one day. Every property has a default so the store can sync through CloudKit later.
@Model
final class ReadingDay {
    var id = UUID()
    /// The book it belongs to. Linked by id so saving reading time never touches the `Book`.
    var bookID = UUID()
    /// The start of the day, in the calendar the time was read in.
    var day = Date()
    var seconds = 0
    var pages = 0
    /// How much of the book these pages moved through, 0 to 1. Used to guess the time left.
    var progress = 0.0

    init(bookID: UUID, day: Date) {
        self.bookID = bookID
        self.day = day
    }
}
