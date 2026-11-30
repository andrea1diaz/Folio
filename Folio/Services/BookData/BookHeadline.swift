import Foundation

/// What the top of the book details screen shows from the fetched data: a short category line, the rating with the most
/// readers behind it, and Fable's synopsis.
struct BookHeadline: Equatable {
    struct Rating: Equatable {
        var score: Double
        var count: Int?
        var source: BookDataSource
    }

    var categories: [String] = []
    var rating: Rating?
    var synopsis = ""
    /// Whether Fable was asked, so a missing synopsis can say it wasn't found.
    var fableChecked = false

    static let categoryLimit = 3
    /// Hardcover's tags are genres first, Fable mixes genres and moods.
    private static let categoryOrder: [BookDataSource] = [.hardcover, .fable]

    init() {}

    init(_ snapshots: [BookDataSnapshot]) {
        let found = snapshots.filter(\.isFound)
        var seen = Set<String>()
        for source in Self.categoryOrder {
            for tag in found.first(where: { $0.source == source })?.tags ?? [] where categories.count < Self.categoryLimit {
                if seen.insert(LibraryFacts.normalized(tag)).inserted { categories.append(tag) }
            }
        }
        rating = found.compactMap { snapshot in snapshot.score.map { Rating(score: $0, count: snapshot.ratingsCount, source: snapshot.source) } }
            .max { ($0.count ?? 0) < ($1.count ?? 0) }
        let fable = snapshots.first { $0.source == .fable }
        synopsis = fable?.synopsis ?? ""
        fableChecked = fable != nil
    }
}
