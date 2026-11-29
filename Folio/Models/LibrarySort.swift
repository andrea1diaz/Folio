import Foundation

/// How the library orders its books. Recommended keeps the rows: reading by last opened, the rest newest first.
enum LibrarySort: String, CaseIterable, Identifiable {
    case recommended
    case title
    case author
    case added
    case lastOpened
    case rating

    var id: String { rawValue }

    var title: String {
        switch self {
        case .recommended: "Recommended"
        case .title: "Title"
        case .author: "Author"
        case .added: "Date added"
        case .lastOpened: "Last opened"
        case .rating: "Rating"
        }
    }

    var symbol: String {
        switch self {
        case .recommended: "sparkles"
        case .title: "textformat"
        case .author: "person"
        case .added: "plus.circle"
        case .lastOpened: "clock"
        case .rating: "star"
        }
    }
}
