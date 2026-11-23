import Foundation
import SwiftData

/// Saves where the person is in a book about a second after the last page turn.
@MainActor
final class ProgressSaver {
    private let book: Book
    private let context: ModelContext
    private var pending: Task<Void, Never>?
    private var latest: (locatorJSON: String, progress: Double)?

    init(book: Book, context: ModelContext) {
        self.book = book
        self.context = context
    }

    func record(locatorJSON: String, progress: Double) {
        latest = (locatorJSON, progress)
        pending?.cancel()
        pending = Task {
            try? await Task.sleep(for: .seconds(1))
            guard !Task.isCancelled else { return }
            flush()
        }
    }

    /// Writes the latest position now, used when the reader closes.
    func flush() {
        pending?.cancel()
        guard let latest else { return }
        self.latest = nil
        book.lastLocatorJSON = latest.locatorJSON
        book.progress = latest.progress
        let previous = book.status
        book.status = ReadingProgress.status(current: previous, progress: latest.progress)
        if previous != .reading && book.status == .reading {
            ReadingLog.startIfNeeded(for: book, context: context)
        }
        context.saveOrLog()
    }
}
