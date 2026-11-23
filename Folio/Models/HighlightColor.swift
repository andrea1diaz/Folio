import Foundation

/// The colors a highlight can have. Each has a name, so color is never the only way to tell them apart.
enum HighlightColor: String, Codable, CaseIterable, Identifiable {
    case violet
    case blue
    case green
    case pink

    var id: Self { self }

    var title: String {
        switch self {
        case .violet: "Violet"
        case .blue: "Blue"
        case .green: "Green"
        case .pink: "Pink"
        }
    }
}
