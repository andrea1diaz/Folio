import Foundation

enum ReaderTheme: String, CaseIterable {
    case paper
    case sepia
    case night

    var title: String {
        switch self {
        case .paper: "Paper"
        case .sepia: "Sepia"
        case .night: "Night"
        }
    }
}
