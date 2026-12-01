import Foundation
import OSLog
import ReadiumShared

enum BookSearch {
    nonisolated static let hitLimit = 200
    nonisolated private static let contextLength = 48

    static func isAvailable(in publication: Publication) -> Bool {
        publication.isSearchable
    }

    /// Matches in reading order, stopping at `hitLimit` or when the task is cancelled.
    static func hits(for query: String, in publication: Publication) async -> [SearchHit] {
        await hits(for: query, in: PublicationBox(publication))
    }

    @concurrent nonisolated private static func hits(for query: String, in box: PublicationBox) async -> [SearchHit] {
        let publication = box.value
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty, case .success(let iterator) = await publication.search(query: trimmed) else { return [] }
        var hits: [SearchHit] = []
        while hits.count < hitLimit, !Task.isCancelled {
            switch await iterator.next() {
            case .success(let page?):
                for locator in page.locators where hits.count < hitLimit {
                    guard let json = LocatorJSON.encode(locator) else { continue }
                    hits.append(
                        SearchHit(
                            id: hits.count, chapter: locator.title ?? "", before: tail(locator.text.before),
                            match: locator.text.highlight ?? trimmed, after: head(locator.text.after), locatorJSON: json,
                            position: locator.locations.totalProgression))
                }
            case .success(nil):
                return hits
            case .failure(let error):
                AppLog.files.error("Search failed after \(hits.count) hits: \(String(describing: error), privacy: .public)")
                return hits
            }
        }
        return hits
    }

    nonisolated static func tail(_ text: String?) -> String {
        String((text ?? "").suffix(contextLength))
    }

    nonisolated static func head(_ text: String?) -> String {
        String((text ?? "").prefix(contextLength))
    }
}
