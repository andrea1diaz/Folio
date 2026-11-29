import Foundation

nonisolated extension Collection {
    /// The first element with the largest positive value, nil when every value is zero or less.
    func earliestMax(by value: (Element) -> Int) -> Element? {
        var best: Element?
        var bestValue = 0
        for element in self where value(element) > bestValue {
            best = element
            bestValue = value(element)
        }
        return best
    }
}
