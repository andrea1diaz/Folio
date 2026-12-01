import Foundation

/// A passage to look up, as a sheet item.
struct LookUpTerm: Identifiable, Equatable {
    let text: String
    var id: String { text }
}
