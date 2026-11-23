import Foundation

/// The places the rail (iPad) and bottom bar (iPhone) switch between.
enum LibrarySection: String, CaseIterable, Identifiable {
    case all
    case reading
    case finished
    case unread

    var id: String { rawValue }

    var title: String {
        switch self {
        case .all: "Library"
        case .reading: "Reading"
        case .finished: "Finished"
        case .unread: "Unread"
        }
    }

    var symbol: String {
        switch self {
        case .all: "books.vertical"
        case .reading: "book"
        case .finished: "checkmark.circle"
        case .unread: "book.closed"
        }
    }

    /// The reading status this section shows, nil for the whole library.
    var status: ReadingStatus? {
        switch self {
        case .all: nil
        case .reading: .reading
        case .finished: .finished
        case .unread: .unread
        }
    }
}
