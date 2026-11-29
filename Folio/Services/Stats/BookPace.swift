import Foundation

/// How fast one book, or a whole period, has been read, and the time a book still needs at that pace.
nonisolated struct BookPace: Equatable, Sendable {
    /// Fewer pages than this give a pace that says more about one sitting than about the reader.
    static let minimumPagesForPace = 10
    /// The time left is guessed only once this many pages of the book were read.
    static let minimumPagesForTimeLeft = 20

    var seconds = 0
    var pages = 0
    var progress = 0.0

    init(_ records: [DayRecord]) {
        for record in records {
            seconds += record.seconds
            pages += record.pages
            progress += record.progress
        }
    }

    var pagesPerHour: Double? {
        guard pages >= Self.minimumPagesForPace, seconds > 0 else { return nil }
        return Double(pages) / (Double(seconds) / 3600)
    }

    /// Seconds to finish the book from where the reader is, nil until enough of it was read to tell.
    func secondsLeft(at bookProgress: Double) -> Int? {
        guard pages >= Self.minimumPagesForTimeLeft, progress > 0, bookProgress < 1 else { return nil }
        return Int((Double(seconds) / progress * (1 - bookProgress)).rounded())
    }
}
