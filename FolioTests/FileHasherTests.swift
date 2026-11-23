import Foundation
import Testing

@testable import Folio

@MainActor
struct FileHasherTests {
    @Test func hashesAFileLikeSha256() async throws {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("hash-\(UUID().uuidString).txt")
        try Data("abc".utf8).write(to: url)
        defer { try? FileManager.default.removeItem(at: url) }

        let hash = try await FileHasher.sha256(of: url)

        #expect(hash == "ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad")
    }
}
