import Foundation

/// Narrows a book's highlights to a typed search and one color, for the annotations sheet.
enum HighlightFilter {
    /// Matches the quote, the comment or the chapter, ignoring case and accents. An empty query and no color keep everything.
    static func apply(_ highlights: [Highlight], query: String, color: HighlightColor?) -> [Highlight] {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        return highlights.filter { highlight in
            (color == nil || highlight.color == color)
                && (trimmed.isEmpty
                    || [highlight.quote, highlight.comment, highlight.chapterTitle].contains { $0.localizedStandardContains(trimmed) })
        }
    }
}
