import Foundation

/// A tile in the library's category row: a section to switch to, or a mood or tag to filter by, with how many books it holds.
struct LibraryCategory: Identifiable, Equatable {
    enum Kind: Equatable {
        case section(LibrarySection)
        case mood(String)
        case tag(String)
    }

    let kind: Kind
    let count: Int

    var id: String {
        switch kind {
        case .section(let section): "section-\(section.id)"
        case .mood(let mood): "mood-\(mood)"
        case .tag(let tag): "tag-\(tag)"
        }
    }

    var title: String {
        switch kind {
        case .section(let section): section.title
        case .mood(let mood): mood.sentenceCased
        case .tag(let tag): tag.capitalized
        }
    }

    private static let moodLimit = 3

    /// The sections that hold books, then the most common moods and tags, `traitLimit` of them in all.
    static func make(books: [Book], facts: LibraryFacts, traitLimit: Int = 6) -> [LibraryCategory] {
        let sections = [LibrarySection.reading, .unread, .finished].compactMap { section -> LibraryCategory? in
            let count = books.count { $0.status == section.status }
            return count > 0 ? LibraryCategory(kind: .section(section), count: count) : nil
        }
        let ids = Set(books.map(\.id))
        let traits = facts.traits.filter { ids.contains($0.key) }.values
        let moods = facts.moodOptions.prefix(moodLimit).map { mood in
            LibraryCategory(kind: .mood(mood), count: traits.count { $0.moods.contains(mood) })
        }
        let tags = facts.tagOptions.prefix(max(0, traitLimit - moods.count)).map { tag in
            LibraryCategory(kind: .tag(tag), count: traits.count { $0.tags.contains(tag) })
        }
        return sections + (moods + tags).filter { $0.count > 0 }
    }
}
