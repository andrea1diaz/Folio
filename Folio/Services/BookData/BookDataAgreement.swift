import Foundation

/// The tags and moods that more than one source names for a book.
nonisolated enum BookDataAgreement {
    /// Each source's tags and moods in. Out come the ones two or more sources share, named by most sources first, then
    /// in the order they first appear, each spelled as the first source wrote it.
    static func shared(_ perSource: [[String]], limit: Int = 8) -> [String] {
        var counts: [String: Int] = [:]
        var spelling: [String: String] = [:]
        var order: [String] = []
        for values in perSource {
            var seen = Set<String>()
            for value in values {
                let key = LibraryFacts.normalized(value)
                guard !key.isEmpty, seen.insert(key).inserted else { continue }
                if spelling[key] == nil {
                    spelling[key] = value
                    order.append(key)
                }
                counts[key, default: 0] += 1
            }
        }
        return order.enumerated().filter { counts[$0.element, default: 0] > 1 }
            .sorted { (counts[$0.element] ?? 0, $1.offset) > (counts[$1.element] ?? 0, $0.offset) }
            .prefix(limit).compactMap { spelling[$0.element] }
    }
}
