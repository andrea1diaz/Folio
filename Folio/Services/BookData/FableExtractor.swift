import Foundation

/// Reads a Fable book page. The score comes from the page's JSON-LD block. The synopsis, spice, content warnings and tags have
/// no markup to rely on (the class names are hashed), so they are found by the visible words around them.
nonisolated enum FableExtractor {
    nonisolated struct Page: Equatable, Sendable {
        var title: String
        var data: FetchedBookData
    }

    static func extract(html: String, pageURL: String) -> Page? {
        let json = jsonLD(in: html)
        guard let title = json?["name"] as? String else { return nil }
        var data = FetchedBookData(sourceURL: (json?["url"] as? String) ?? pageURL)
        if let rating = json?["aggregateRating"] as? [String: Any] {
            data.score = (rating["ratingValue"] as? NSNumber)?.doubleValue
            data.ratingsCount = (rating["reviewCount"] as? NSNumber)?.intValue
        }
        data.synopsis = synopsis(in: html)
        let lines = textLines(in: html)
        (data.spice, data.spiceDetail) = spice(in: lines)
        data.warnings = warnings(in: lines)
        data.tags = tags(in: lines)
        return Page(title: title, data: data)
    }

    private static func jsonLD(in html: String) -> [String: Any]? {
        guard let match = html.firstMatch(of: /<script type="application\/ld\+json">(.*?)<\/script>/.dotMatchesNewlines()),
            let data = String(match.1).data(using: .utf8)
        else { return nil }
        return (try? JSONSerialization.jsonObject(with: data)) as? [String: Any]
    }

    private static func textLines(in html: String) -> [String] {
        html
            .replacing(/<script.*?<\/script>|<style.*?<\/style>/.dotMatchesNewlines(), with: "")
            .replacing(/<[^>]+>/, with: "\n")
            .components(separatedBy: .newlines)
            .map { decoded($0).trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty }
    }

    private static func decoded(_ text: String) -> String {
        text.replacing("&quot;", with: "\"").replacing("&#39;", with: "'").replacing("&#x27;", with: "'").replacing("&nbsp;", with: " ")
            .replacing("&lt;", with: "<").replacing("&gt;", with: ">").replacing("&amp;", with: "&")
    }

    /// The first run of text under the "Description" heading: one element whose paragraphs are split by blank lines (two or
    /// more `<br>`), with a single `<br>` kept as a line break.
    private static func synopsis(in html: String) -> String {
        guard let after = html.firstMatch(of: /<h2[^>]*>\s*Description\s*<\/h2>/)?.range.upperBound,
            let text = html[after...].firstMatch(of: /<(?:div|p)[^>]*>((?:[^<]|<br\s*\/?>|<\/?(?:i|em|b|strong|a)\b[^>]*>)+)<\/(?:div|p)>/)
        else { return "" }
        return String(text.1).split(separator: /(?:<br\s*\/?>\s*){2,}/)
            .map { paragraph in
                decoded(String(paragraph).replacing(/<br\s*\/?>/, with: "\n").replacing(/<[^>]+>/, with: ""))
                    .trimmingCharacters(in: .whitespacesAndNewlines)
            }
            .filter { !$0.isEmpty }
            .joined(separator: "\n\n")
    }

    /// The label and one line of detail after "Most readers rated this", the flame emoji line skipped.
    private static func spice(in lines: [String]) -> (label: String, detail: String) {
        guard let start = lines.firstIndex(where: { $0.hasPrefix("Most readers rated this") }) else { return ("", "") }
        let block = lines.dropFirst(start + 1).prefix(4).prefix { !$0.hasPrefix("Content Warnings") && !$0.hasPrefix("Books Similar") }
            .filter { $0.contains(where: \.isLetter) }
        guard let label = block.first else { return ("", "") }
        return (label, block.dropFirst().prefix(2).joined(separator: ". "))
    }

    /// Name and count lines after "Content Warnings", ending at the first line that is not followed by a count.
    private static func warnings(in lines: [String]) -> [ContentWarning] {
        guard let start = lines.firstIndex(of: "Content Warnings") else { return [] }
        var found: [ContentWarning] = []
        var index = start + 1
        while index + 1 < lines.count, let count = Int(lines[index + 1].replacing(",", with: "")) {
            found.append(ContentWarning(name: lines[index], count: count))
            index += 2
        }
        return found
    }

    /// The short lines just above the "About <author>" heading after the description, such as "Fantasy" or "Adventurous".
    /// The site menu has its own "About" earlier on the page, so the search starts at "Description".
    private static func tags(in lines: [String]) -> [String] {
        guard let description = lines.firstIndex(of: "Description"),
            let about = lines[description...].firstIndex(where: { $0 == "About" || $0.hasPrefix("About ") })
        else { return [] }
        var tags: [String] = []
        for line in lines[(description + 1)..<about].reversed() {
            guard line.count <= 24, line.split(separator: " ").count <= 3, !line.contains("#"), !line.hasSuffix(":"), line != "Description" else { break }
            tags.insert(line, at: 0)
        }
        return Array(tags.suffix(12))
    }
}
