import Foundation
import Testing
import UIKit

@testable import Folio

@MainActor
struct CoverImageCacheTests {
    @Test func aCoverIsOnlyCachedAfterItHasBeenLoaded() async throws {
        let url = FileManager.default.temporaryDirectory.appending(path: "\(UUID().uuidString).jpg")
        let data = UIGraphicsImageRenderer(size: CGSize(width: 40, height: 60)).jpegData(withCompressionQuality: 0.8) { context in
            UIColor.red.setFill()
            context.fill(CGRect(x: 0, y: 0, width: 40, height: 60))
        }
        try data.write(to: url)
        defer { try? FileManager.default.removeItem(at: url) }

        #expect(CoverImageCache.cached(at: url, maxPixel: 30) == nil)
        #expect(await CoverImageCache.image(at: url, maxPixel: 30) != nil)
        #expect(CoverImageCache.cached(at: url, maxPixel: 30) != nil)
        #expect(CoverImageCache.cached(at: url, maxPixel: 60) == nil)
    }
}
