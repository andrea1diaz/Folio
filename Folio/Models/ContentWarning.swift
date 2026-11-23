import Foundation

/// A content warning and how many readers flagged it.
nonisolated struct ContentWarning: Codable, Hashable, Sendable {
    var name: String
    var count: Int
}
