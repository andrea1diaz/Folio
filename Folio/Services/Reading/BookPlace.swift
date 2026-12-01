import Foundation
import ReadiumShared

enum BookPlace {
    /// The locator for a place 0 to 1 through the book, as JSON, from Readium's positions.
    static func locatorJSON(atProgression progression: Double, in publication: Publication) async -> String? {
        await locatorJSON(atProgression: min(max(progression, 0), 1), in: PublicationBox(publication))
    }

    @concurrent nonisolated private static func locatorJSON(atProgression progression: Double, in box: PublicationBox) async -> String? {
        guard let locator = await box.value.locate(progression: progression) else { return nil }
        return LocatorJSON.encode(locator)
    }
}
