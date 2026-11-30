import Foundation

/// Where a book's public data comes from.
nonisolated enum BookDataSource: String, Codable, CaseIterable, Sendable {
    case fable
    case hardcover

    var name: String {
        switch self {
        case .fable: "Fable"
        case .hardcover: "Hardcover"
        }
    }
}
