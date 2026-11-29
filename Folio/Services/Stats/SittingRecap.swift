import Foundation

/// What one time in the reader added up to, shown for a moment after the book closes.
nonisolated struct SittingRecap: Equatable, Sendable {
    /// Shorter sittings, like opening a book to check a page, get no recap.
    static let minimumSeconds = 60

    var seconds = 0
    var pages = 0

    var isWorthShowing: Bool { seconds >= Self.minimumSeconds }

    /// "24 min, 8 pages read".
    var message: String {
        "\(ReadingDurationText.short(seconds))\(pagesPart) read"
    }

    var spokenMessage: String {
        "\(ReadingDurationText.spoken(seconds))\(pagesPart) read"
    }

    private var pagesPart: String {
        pages == 0 ? "" : ", \(pages) \(pages == 1 ? "page" : "pages")"
    }
}
