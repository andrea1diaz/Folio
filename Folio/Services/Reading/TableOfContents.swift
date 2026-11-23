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
                    href: locator.href.string, locatorJSON: json))
        }
        if skipped > 0 { AppLog.files.error("Contents skipped \(skipped) entries with no position") }
        return entries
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
