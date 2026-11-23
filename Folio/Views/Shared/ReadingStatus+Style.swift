import SwiftUI

extension ReadingStatus {
    var label: String {
        switch self {
        case .unread: "Unread"
        case .reading: "Reading"
        case .finished: "Finished"
        }
    }

    var symbol: String {
        switch self {
        case .unread: "book.closed"
        case .reading: "book"
        case .finished: "checkmark.circle"
        }
    }

    var color: Color {
        switch self {
        case .unread: .statusUnread
        case .reading: .statusReading
        case .finished: .statusFinished
        }
    }
}
