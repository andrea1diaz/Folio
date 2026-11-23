import Foundation
import ReadiumShared
import ReadiumStreamer

enum PublicationLoadError: Error {
    case unreadable
}

enum PublicationLoader {
    /// Opens a DRM-free EPUB with Readium. The caller owns the returned publication.
    @concurrent nonisolated static func open(_ url: URL) async throws -> sending Publication {
        guard let fileURL = FileURL(url: url) else { throw PublicationLoadError.unreadable }
        let httpClient = DefaultHTTPClient()
        let assetRetriever = AssetRetriever(httpClient: httpClient)
        let opener = PublicationOpener(
            parser: DefaultPublicationParser(httpClient: httpClient, assetRetriever: assetRetriever, pdfFactory: DefaultPDFDocumentFactory()))
        let asset = try await assetRetriever.retrieve(url: fileURL).get()
        return try await opener.open(asset: asset, allowUserInteraction: false).get()
    }
}
