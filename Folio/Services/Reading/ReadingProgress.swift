import Foundation

enum ReadingProgress {
    /// A book you start reading becomes "reading". A finished book stays finished when you reread it.
    static func status(current: ReadingStatus, progress: Double) -> ReadingStatus {
        guard current != .finished else { return .finished }
        return progress > 0 ? .reading : current
    }
}
