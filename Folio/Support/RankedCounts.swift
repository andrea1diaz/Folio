import Foundation

/// How many of the sets hold each value, the most common first and ties in alphabetical order.
nonisolated enum RankedCounts {
    static func make(_ perBook: [Set<String>]) -> [(value: String, count: Int)] {
        var counts: [String: Int] = [:]
        for values in perBook { for value in values { counts[value, default: 0] += 1 } }
        return counts.map { (value: $0.key, count: $0.value) }.sorted(by: ranksBefore)
    }

    private static func ranksBefore(_ lhs: (value: String, count: Int), _ rhs: (value: String, count: Int)) -> Bool {
        lhs.count == rhs.count ? lhs.value < rhs.value : lhs.count > rhs.count
    }
}
