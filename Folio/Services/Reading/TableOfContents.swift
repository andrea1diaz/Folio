import Foundation
import OSLog
import ReadiumShared

enum TableOfContents {
    /// The book's contents in reading order, nested chapters indented by depth.
    static func entries(of publication: Publication) async -> [ContentsEntry] {
        await entries(in: PublicationBox(publication))
    }

    @concurrent nonisolated private static func entries(in box: PublicationBox) async -> [ContentsEntry] {
        let publication = box.value
        guard case .success(let links) = await publication.tableOfContents() else { return [] }
        let starts = await fileStarts(of: publication)
        var entries: [ContentsEntry] = []
        var skipped = 0
        for (link, depth) in flatten(links) {
            guard let locator = await publication.locate(link), let json = LocatorJSON.encode(locator) else {
                skipped += 1
                continue
            }
            entries.append(
                ContentsEntry(
                    id: entries.count, title: displayTitle(link.title), depth: depth,
                    href: locator.href.string, locatorJSON: json, position: starts[locator.href.string]))
        }
        if skipped > 0 { AppLog.files.error("Contents skipped \(skipped) entries with no position") }
        return entries
    }

    /// Where each file of the reading order starts in the book, from Readium's positions.
    @concurrent nonisolated private static func fileStarts(of publication: Publication) async -> [String: Double] {
        guard case .success(let positions) = await publication.positionsByReadingOrder() else { return [:] }
        var starts: [String: Double] = [:]
        for first in positions.compactMap(\.first) {
            if let start = first.locations.totalProgression { starts[first.href.string] = start }
        }
        return starts
    }

    /// The chapter name for a place in the book: the title Readium gives it, else the contents entry for its file.
    nonisolated static func chapterTitle(title: String?, href: String, in entries: [ContentsEntry]) -> String {
        if let title, !title.isEmpty { return title }
        return self.title(forHref: href, in: entries) ?? ""
    }

    /// The chapter to step to from the file being read: the next entry in another file, or the start of the file before.
    nonisolated static func neighbor(of href: String, in entries: [ContentsEntry], forward: Bool) -> ContentsEntry? {
        guard let first = entries.firstIndex(where: { $0.href == href }) else { return nil }
        if forward { return entries[(first + 1)...].first { $0.href != href } }
        guard first > 0 else { return nil }
        let previous = entries[first - 1].href
        return entries.first { $0.href == previous }
    }

    /// The chapter at a place in the book: the first entry of the last file starting at or before it.
    nonisolated static func entry(at position: Double, in entries: [ContentsEntry]) -> ContentsEntry? {
        guard let last = entries.last(where: { ($0.position ?? .infinity) <= position }) else { return nil }
        return entries.first { $0.href == last.href }
    }

    /// Where the top-level chapters start, for the ticks on the progress scrubber. The book's start is left out.
    nonisolated static func chapterStarts(in entries: [ContentsEntry]) -> [Double] {
        Array(Set(entries.filter { $0.depth == 0 }.compactMap(\.position).filter { $0 > 0 })).sorted()
    }

    /// The chapter a file belongs to: the first contents entry pointing at it.
    nonisolated static func title(forHref href: String, in entries: [ContentsEntry]) -> String? {
        entries.first { $0.href == href }?.title
    }

    nonisolated static func displayTitle(_ title: String?) -> String {
        let trimmed = title?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        return trimmed.isEmpty ? "Untitled" : trimmed
    }

    nonisolated static func flatten(_ links: [Link], depth: Int = 0) -> [(link: Link, depth: Int)] {
        links.flatMap { [($0, depth)] + flatten($0.children, depth: depth + 1) }
    }
}
