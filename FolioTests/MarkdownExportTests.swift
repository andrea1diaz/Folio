import Foundation
import Testing

@testable import Folio

@MainActor
struct MarkdownExportTests {
    @Test func aBookWithHighlightsCommentsAndBookmarksReadsInOrder() {
        let text = MarkdownExport.markdown(
            title: "The Book", authors: "Jane Author",
            highlights: [
                .init(quote: "First quote", chapterTitle: "One", colorTitle: "Violet", comment: ""),
                .init(quote: "Second quote", chapterTitle: "One", colorTitle: "Blue", comment: "Think about this"),
                .init(quote: "Third quote", chapterTitle: "Two", colorTitle: "Pink", comment: ""),
            ],
            bookmarks: [.init(chapterTitle: "Two", position: 0.426)])

        #expect(
            text == """
                # The Book
                *Jane Author*

                ## Highlights

                ### One

                > First quote

                *Violet highlight*

                > Second quote

                *Blue highlight*

                Comment: Think about this

                ### Two

                > Third quote

                *Pink highlight*

                ## Bookmarks

                - Two, 43%

                """)
    }

    @Test func aMultiLineQuoteKeepsEveryLineQuoted() {
        let text = MarkdownExport.markdown(
            title: "B", authors: "", highlights: [.init(quote: "line one\nline two", chapterTitle: "", colorTitle: "Green", comment: "")], bookmarks: [])

        #expect(text.contains("> line one\n> line two"))
        #expect(text.contains("### Other"))
    }

    @Test func anEmptyBookSaysSo() {
        let text = MarkdownExport.markdown(title: "", authors: "", highlights: [], bookmarks: [])

        #expect(text.hasPrefix("# Untitled"))
        #expect(text.contains("No highlights or bookmarks yet."))
    }

    @Test func theFileNameDropsCharactersFileSystemsRefuse() {
        #expect(MarkdownExport.fileName(for: "A/B: C?") == "A B  C annotations.md")
        #expect(MarkdownExport.fileName(for: "  ") == "Book annotations.md")
    }

    @Test func aMultiLineCommentKeepsItsLineBreaks() {
        let text = MarkdownExport.markdown(
            title: "B", authors: "",
            highlights: [.init(quote: "Q", chapterTitle: "One", colorTitle: "Blue", comment: "first\nsecond")], bookmarks: [])

        #expect(text.contains("Comment: first  \nsecond"))
    }

    @Test func eachExportGetsItsOwnFolderAndCleanUpRemovesThemAll() async throws {
        let root = FileManager.default.temporaryDirectory.appendingPathComponent("MarkdownExportTests-\(UUID().uuidString)")
        let first = try #require(await MarkdownExport.writeFile(markdown: "# One\n", fileName: "Test annotations.md", in: root))
        let second = try #require(await MarkdownExport.writeFile(markdown: "# Two\n", fileName: "Test annotations.md", in: root))

        #expect(first != second)
        #expect(try String(contentsOf: first, encoding: .utf8) == "# One\n")
        #expect(try String(contentsOf: second, encoding: .utf8) == "# Two\n")
        await MarkdownExport.removeFiles(in: root)
        #expect(!FileManager.default.fileExists(atPath: root.path))
    }

    @Test func cleaningUpWhereNothingWasWrittenIsHarmless() async {
        let root = FileManager.default.temporaryDirectory.appendingPathComponent("MarkdownExportTests-\(UUID().uuidString)")

        await MarkdownExport.removeFiles(in: root)

        #expect(!FileManager.default.fileExists(atPath: root.path))
    }
}
