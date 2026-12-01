import Foundation
import ReadiumShared
import UIKit

enum EPUBMetadataReader {
    private static let coverMaxPixel: CGFloat = 900

    /// Opens the EPUB with Readium and reads its title, authors, language, ISBN or ASIN and cover.
    @concurrent nonisolated static func read(from url: URL) async throws -> EPUBMetadata {
        let publication = try await PublicationLoader.open(url)
        let metadata = publication.metadata

        var coverJPEG: Data?
        if case .success(let image?) = await publication.coverFitting(maxSize: CGSize(width: coverMaxPixel, height: coverMaxPixel)) {
            coverJPEG = image.jpegData(compressionQuality: 0.85)
        }

        var seen = Set<String>()
        let authors = metadata.authors.map(\.name).filter { seen.insert($0).inserted }

        return EPUBMetadata(
            title: metadata.title ?? "",
            authors: authors,
            language: metadata.languages.first ?? "",
            isbn: ISBN.normalized(from: metadata.identifier) ?? "",
            asin: ASIN.normalized(from: metadata.identifier) ?? "",
            coverJPEG: coverJPEG)
    }
}
