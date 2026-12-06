import CoreTransferable
import SwiftUI
import UniformTypeIdentifiers

/// What the shared recap image shows, drawn only when the person shares it.
nonisolated struct StatsRecap: Sendable, Transferable {
    static let width: CGFloat = 600

    /// "My reading in 2026".
    let title: String
    let booksFinished: Int
    let periodName: String
    let goal: Int
    let tiles: [StatTileContent]

    static var transferRepresentation: some TransferRepresentation {
        DataRepresentation(exportedContentType: .png) { recap in try await recap.png() }
            .suggestedFileName("Reading stats.png")
    }

    /// Always light and at the default text size, so the image looks the same whoever opens it.
    @MainActor
    private func png() throws -> Data {
        let renderer = ImageRenderer(
            content: StatsRecapCard(recap: self).environment(\.colorScheme, .light).dynamicTypeSize(.large))
        renderer.scale = 3
        guard let data = renderer.uiImage?.pngData() else { throw CocoaError(.fileWriteUnknown) }
        return data
    }
}
