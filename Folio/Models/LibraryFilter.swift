import Foundation

/// What the person narrowed the library to with the book data already fetched. Tags and warnings are lowercase.
struct LibraryFilter: Equatable {
    /// A book needs at least one of these tags.
    var tags: Set<String> = []
    /// A book with any of these warnings is hidden.
    var hiddenWarnings: Set<String> = []

    var isActive: Bool { !tags.isEmpty || !hiddenWarnings.isEmpty }

    /// How many choices are on, for the menu's accessibility value.
    var count: Int { tags.count + hiddenWarnings.count }

    /// A book with no book data can't have a tag, and has no warning to hide.
    func matches(_ traits: LibraryFacts.Traits?) -> Bool {
        if !tags.isEmpty {
            guard let traits, !tags.isDisjoint(with: traits.tags) else { return false }
        }
        if let traits, !hiddenWarnings.isDisjoint(with: traits.warnings) { return false }
        return true
    }
}
