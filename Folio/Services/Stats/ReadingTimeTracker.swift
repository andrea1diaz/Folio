import Foundation
import SwiftData

/// Counts the time and pages read while a book is open, and writes them into today's row every half minute and on pause.
@MainActor
final class ReadingTimeTracker {
    private let bookID: UUID
    private let context: ModelContext
    private var activity = ReadingActivity()
    private var writer: Task<Void, Never>?
    /// Everything written since the book opened, for the recap when it closes.
    private(set) var sitting = SittingRecap()

    init(bookID: UUID, context: ModelContext) {
        self.bookID = bookID
        self.context = context
    }

    func start(at date: Date = .now) {
        activity.resume(at: date)
        writer?.cancel()
        writer = Task { [weak self] in
            while !Task.isCancelled {
                try? await Task.sleep(for: .seconds(30))
                guard !Task.isCancelled else { return }
                self?.write()
            }
        }
    }

    func pageChanged(position: Int?, progress: Double, at date: Date = .now) {
        activity.pageChanged(position: position, progress: progress, at: date)
    }

    /// Stops the clock and writes what's left, used when the reader closes or the app leaves the foreground.
    func pause(at date: Date = .now) {
        writer?.cancel()
        writer = nil
        activity.pause(at: date)
        write(at: date)
    }

    private func write(at date: Date = .now) {
        activity.checkpoint(at: date)
        let taken = activity.take()
        sitting.seconds += taken.seconds
        sitting.pages += taken.pages
        ReadingDayStore.add(
            seconds: taken.seconds, pages: taken.pages, progress: taken.progress, bookID: bookID, on: taken.readAt ?? date, context: context)
    }
}
