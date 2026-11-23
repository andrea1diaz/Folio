import Foundation
import OSLog

/// A book's highlights, comments and bookmarks as a Markdown document, built from plain values.
nonisolated enum MarkdownExport {
    struct Highlight: Sendable {
        let quote: String
        let chapterTitle: String
        let colorTitle: String
        let comment: String
    }

    struct Bookmark: Sendable {
        let chapterTitle: String
        let position: Double
    }

    static let untitledChapter = "Other"

    static func markdown(title: String, authors: String, highlights: [Highlight], bookmarks: [Bookmark]) -> String {
        var lines = ["# \(title.isEmpty ? "Untitled" : title)"]
        if !authors.isEmpty { lines.append("*\(authors)*") }
        if highlights.isEmpty && bookmarks.isEmpty {
            lines += ["", "No highlights or bookmarks yet."]
        }
        if !highlights.isEmpty {
            lines += ["", "## Highlights"]
            var chapter: String?
            for highlight in highlights {
                let name = highlight.chapterTitle.isEmpty ? untitledChapter : highlight.chapterTitle
                if name != chapter {
                    lines += ["", "### \(name)"]
                    chapter = name
                }
                lines.append("")
                lines += highlight.quote.split(whereSeparator: \.isNewline).map { "> \($0)" }
                lines.append("")
                lines.append("*\(highlight.colorTitle) highlight*")
                if !highlight.comment.isEmpty {
                    // Two trailing spaces keep a line break inside the paragraph.
                    lines += ["", "Comment: " + highlight.comment.components(separatedBy: .newlines).joined(separator: "  \n")]
                }
            }
        }
        if !bookmarks.isEmpty {
            lines += ["", "## Bookmarks", ""]
            lines += bookmarks.map { bookmark in
                let name = bookmark.chapterTitle.isEmpty ? untitledChapter : bookmark.chapterTitle
                return "- \(name), \(Int((bookmark.position * 100).rounded()))%"
            }
        }
        return lines.joined(separator: "\n") + "\n"
    }

    /// A file name safe on any file system, from the book's title.
    static func fileName(for title: String) -> String {
        let forbidden = CharacterSet(charactersIn: "/\\:?*\"<>|").union(.controlCharacters)
        let cleaned = title.components(separatedBy: forbidden).joined(separator: " ")
            .trimmingCharacters(in: .whitespacesAndNewlines)
        return "\(cleaned.isEmpty ? "Book" : String(cleaned.prefix(80))) annotations.md"
    }

    /// Writes the document to its own temporary folder ready to share, nil when it can't be written. Each call gets a
    /// folder of its own, so an older export finishing late can never overwrite a newer one.
    @concurrent static func writeFile(markdown: String, fileName: String, in root: URL = rootURL) async -> URL? {
        let folder = root.appendingPathComponent(UUID().uuidString)
        let url = folder.appendingPathComponent(fileName)
        do {
            try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
            try markdown.write(to: url, atomically: true, encoding: .utf8)
            return url
        } catch {
            AppLog.files.error("Export write failed: \(error.localizedDescription, privacy: .public)")
            return nil
        }
    }

    @concurrent static func removeFiles(in root: URL = rootURL) async {
        do {
            try FileManager.default.removeItem(at: root)
        } catch let error as CocoaError where error.code == .fileNoSuchFile {
            return
        } catch {
            AppLog.files.error("Export cleanup failed: \(error.localizedDescription, privacy: .public)")
        }
    }

    static var rootURL: URL {
        FileManager.default.temporaryDirectory.appendingPathComponent("Folio-export")
    }
}
