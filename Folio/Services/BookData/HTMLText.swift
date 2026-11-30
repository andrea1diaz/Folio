import Foundation

/// Plain text from the bits of HTML that book pages and APIs return.
nonisolated enum HTMLText {
    /// The common entities as characters, `&amp;` last so "&amp;lt;" stays "&lt;".
    static func decoded(_ text: String) -> String {
        text.replacing("&quot;", with: "\"").replacing("&#39;", with: "'").replacing("&#x27;", with: "'").replacing("&nbsp;", with: " ")
            .replacing("&lt;", with: "<").replacing("&gt;", with: ">").replacing("&amp;", with: "&")
    }

    /// Tags dropped, a `<br>` kept as a line break, entities decoded and the ends trimmed.
    static func plain(_ text: String) -> String {
        decoded(text.replacing(/<br\s*\/?>/, with: "\n").replacing(/<[^>]+>/, with: "")).trimmingCharacters(in: .whitespacesAndNewlines)
    }
}
