import Foundation

enum ISBN {
    /// The ISBN-13 inside an identifier such as `urn:isbn:978-1-66595-490-7`, `9781665954907` or an ISBN-10, nil when there is none.
    nonisolated static func normalized(from identifier: String?) -> String? {
        guard let identifier else { return nil }
        let compact = identifier.filter { $0.isNumber || $0 == "X" || $0 == "x" }.uppercased()
        if compact.count == 13, compact.allSatisfy(\.isNumber), isValid13(compact) { return compact }
        if compact.count == 10, let converted = convert10(compact) { return converted }
        return nil
    }

    nonisolated private static func isValid13(_ digits: String) -> Bool {
        let values = digits.compactMap(\.wholeNumberValue)
        guard values.count == 13 else { return false }
        let sum = values.enumerated().reduce(0) { $0 + $1.element * ($1.offset.isMultiple(of: 2) ? 1 : 3) }
        return sum % 10 == 0
    }

    nonisolated private static func isValid10(_ digits: String) -> Bool {
        guard digits.dropLast().allSatisfy(\.isNumber) else { return false }
        let sum = digits.enumerated().reduce(0) { total, item in
            let value = item.element == "X" ? 10 : (item.element.wholeNumberValue ?? 0)
            return total + value * (10 - item.offset)
        }
        return sum % 11 == 0
    }

    nonisolated private static func convert10(_ isbn10: String) -> String? {
        guard isValid10(isbn10) else { return nil }
        let body = "978" + isbn10.prefix(9)
        guard body.allSatisfy(\.isNumber) else { return nil }
        let values = body.compactMap(\.wholeNumberValue)
        let sum = values.enumerated().reduce(0) { $0 + $1.element * ($1.offset.isMultiple(of: 2) ? 1 : 3) }
        return body + String((10 - sum % 10) % 10)
    }
}
