import Foundation

/// Where a book's public data comes from.
nonisolated enum BookDataSource: String, Codable, CaseIterable, Sendable {
    case fable
    case hardcover
    case openLibrary

    var name: String {
        switch self {
        case .fable: "Fable"
        case .hardcover: "Hardcover"
        case .openLibrary: "Open Library"
        }
    }
}
