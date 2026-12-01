import Foundation

enum ASIN {
    /// The Kindle ASIN inside an identifier, a bare `B0F99GFWGM`, `urn:asin:B0F99GFWGM`, or an Amazon or Fable link, nil when
    /// there is none. Only ASINs starting with B count: a book with an ISBN has its ISBN-10 as its ASIN, which adds nothing.
    nonisolated static func normalized(from identifier: String?) -> String? {
        guard let identifier, let match = identifier.uppercased().firstMatch(of: /(?:^|[^A-Z0-9])(B[0-9A-Z]{9})(?:$|[^A-Z0-9])/) else {
            return nil
        }
        return String(match.1)
    }
}
