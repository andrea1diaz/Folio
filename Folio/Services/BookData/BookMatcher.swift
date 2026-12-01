import Foundation

/// Decides whether a source's book is the one in the library, from titles and authors.
nonisolated enum BookMatcher {
    nonisolated struct Candidate: Sendable {
        var title: String
        var authors: [String]
        var isbn: String
        /// Every ISBN-13 the source lists for the book, `isbn` first.
        var editions: [String] = []
    }

    /// The candidate with the same title and a shared author, an exact title before one that only matches before a subtitle.
    static func bestMatch(title: String, authors: [String], in candidates: [Candidate]) -> Candidate? {
        let matches = candidates.filter { titlesMatch(title, $0.title) && authorsOverlap(authors, $0.authors) }
        return matches.first { titleKeys($0.title).first == titleKeys(title).first } ?? matches.first
    }

    /// Equal once series, case, accents and punctuation are ignored, or equal before a subtitle.
    static func titlesMatch(_ first: String, _ second: String) -> Bool {
        let firstKeys = titleKeys(first)
        return titleKeys(second).contains { firstKeys.contains($0) }
    }

    /// The title as sent to a search: only the part before a subtitle or a series, so "Book: Extra (Series, #1)" asks for "Book".
    /// A title that starts with one of those marks, such as "(Un)Lucky", is sent whole.
    static func searchTitle(_ title: String) -> String {
        let whole = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard let cut = whole.firstIndex(where: { $0 == ":" || $0 == "(" }), cut != whole.startIndex else { return whole }
        let main = whole[..<cut].trimmingCharacters(in: .whitespacesAndNewlines)
        return main.isEmpty ? whole : main
    }

    /// A source's title without the series it adds in brackets: "Fourth Wing (The Empyrean, #1)" is "Fourth Wing", while
    /// "2001: A Space Odyssey" keeps its subtitle because that is how the source names the book.
    static func shownTitle(fromSource title: String) -> String {
        title.replacing(/\s*\([^)]*\)\s*$/, with: "").trimmingCharacters(in: .whitespacesAndNewlines)
    }

    /// The same surname and a compatible first name or initial. Unknown authors on either side never rule a book out.
    static func authorsOverlap(_ first: [String], _ second: [String]) -> Bool {
        guard !first.isEmpty, !second.isEmpty else { return true }
        let secondNames = second.map(splitName)
        return first.map(splitName).contains { name in
            secondNames.contains { other in
                name.last == other.last && firstNamesAgree(name.first, other.first)
            }
        }
    }

    /// Full first names must be equal, an initial only needs to start the other name.
    private static func firstNamesAgree(_ first: String, _ second: String) -> Bool {
        if first.isEmpty || second.isEmpty { return true }
        if first.count > 1, second.count > 1 { return first == second }
        return first.first == second.first
    }

    /// "Rebecca Yarros" and "Yarros, Rebecca" both give the first name and the surname.
    private static func splitName(_ name: String) -> (first: String, last: String) {
        let parts = name.split(separator: ",", maxSplits: 1).map { normalized(String($0)) }
        if parts.count == 2 { return (parts[1], parts[0]) }
        let words = normalized(name).split(separator: " ").map(String.init)
        return (words.dropLast().first ?? "", words.last ?? "")
    }

    private static func titleKeys(_ title: String) -> [String] {
        let withoutSeries = title.replacing(/\s*\([^)]*\)/, with: "")
        let beforeSubtitle = withoutSeries.split(separator: ":", maxSplits: 1).first.map(String.init) ?? withoutSeries
        return [dropArticle(normalized(withoutSeries)), dropArticle(normalized(beforeSubtitle))].filter { !$0.isEmpty }
    }

    private static func dropArticle(_ text: String) -> String {
        for article in ["the ", "a ", "an "] where text.hasPrefix(article) { return String(text.dropFirst(article.count)) }
        return text
    }

    private static func normalized(_ text: String) -> String {
        let folded = text.folding(options: [.diacriticInsensitive, .caseInsensitive], locale: nil)
        let letters = folded.map { $0.isLetter || $0.isNumber ? $0 : " " }
        return String(letters).split(separator: " ").joined(separator: " ")
    }
}
