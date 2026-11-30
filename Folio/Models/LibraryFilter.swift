import Foundation

/// What the person narrowed the library to with the book data already fetched. Every value is lowercase.
/// Each group keeps books with any of its choices, and a book has to pass every group.
struct LibraryFilter: Equatable {
    /// A book needs at least one of these tags.
    var tags: Set<String> = []
    /// A book needs at least one of these moods.
    var moods: Set<String> = []
    /// A book with any of these warnings is hidden.
    var hiddenWarnings: Set<String> = []
    /// A book with any of these spice levels is hidden.
    var hiddenSpice: Set<String> = []

    var isActive: Bool { count > 0 }

    /// How many choices are on, for the menu's accessibility value.
    var count: Int { tags.count + moods.count + hiddenWarnings.count + hiddenSpice.count }

    /// "Sorted by title, 2 filters on", empty when the library is as it comes.
    func spokenValue(sort: LibrarySort) -> String {
        var parts: [String] = []
        if sort != .recommended { parts.append("Sorted by \(sort.title.lowercased())") }
        if count > 0 { parts.append("\(count) \(count == 1 ? "filter" : "filters") on") }
        return parts.joined(separator: ", ")
    }

    /// A book with no book data can't have a tag or a mood, and has nothing to hide.
    func matches(_ traits: LibraryFacts.Traits?) -> Bool {
        if !tags.isEmpty {
            guard let traits, !tags.isDisjoint(with: traits.tags) else { return false }
        }
        if !moods.isEmpty {
            guard let traits, !moods.isDisjoint(with: traits.moods) else { return false }
        }
        guard let traits else { return true }
        return hiddenWarnings.isDisjoint(with: traits.warnings) && hiddenSpice.isDisjoint(with: traits.spice)
    }
}
