import Foundation

/// What a sitting in the reader adds up to: the time spent and the pages moved forward through.
nonisolated struct ReadingActivity: Equatable, Sendable {
    /// A page left longer than this counts only this long, so a book left open stops counting.
    static let idleLimit: TimeInterval = 5 * 60
    /// Readium positions a page turn moves forward. A position is about 1 KB of the chapter file, markup included, so a wide
    /// two-page spread of small text can move several. Bigger jumps come from the contents or search and aren't reading.
    static let pagesPerTurn = 1...12

    private var seconds: TimeInterval = 0
    private var pages = 0
    private var progress = 0.0
    private var lastEvent: Date?
    /// Time already counted on the page shown now, so a page never counts more than `idleLimit`.
    private var countedOnPage: TimeInterval = 0
    /// The end of the last stretch of time counted, so time is booked to the day it was read.
    private var countedUntil: Date?
    private var lastPosition: Int?
    private var lastProgress: Double?

    /// The reader is on screen again. Time counts from here.
    mutating func resume(at date: Date) {
        lastEvent = date
        countedOnPage = 0
    }

    /// A new page is shown: the time on the page before counts, and a short move forward counts as pages.
    mutating func pageChanged(position: Int?, progress: Double, at date: Date) {
        countTime(until: date)
        lastEvent = date
        countedOnPage = 0
        if let position, let lastPosition, let lastProgress, Self.pagesPerTurn.contains(position - lastPosition) {
            pages += position - lastPosition
            self.progress += max(0, progress - lastProgress)
        }
        lastPosition = position
        lastProgress = progress
    }

    /// The reader closed or the app left the foreground: the current page counts and the clock stops.
    mutating func pause(at date: Date) {
        countTime(until: date)
        lastEvent = nil
    }

    /// Counts the time on the page shown now without waiting for a page turn, so a save mid-page keeps it.
    mutating func checkpoint(at date: Date) {
        countTime(until: date)
        if lastEvent != nil { lastEvent = date }
    }

    /// Hands over what was counted so far in whole seconds, keeping the leftover fraction for next time.
    mutating func take() -> (seconds: Int, pages: Int, progress: Double, readAt: Date?) {
        let whole = Int(seconds)
        let taken = (whole, pages, progress, countedUntil)
        seconds -= TimeInterval(whole)
        pages = 0
        progress = 0
        return taken
    }

    private mutating func countTime(until date: Date) {
        guard let lastEvent else { return }
        let counted = min(max(date.timeIntervalSince(lastEvent), 0), max(Self.idleLimit - countedOnPage, 0))
        seconds += counted
        countedOnPage += counted
        if counted > 0 { countedUntil = lastEvent.addingTimeInterval(counted) }
    }
}
