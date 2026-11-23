import Foundation
import OSLog
import UIKit

/// Cover thumbnails decoded once per size and kept, so scrolling a shelf never decodes a cover twice.
enum CoverImageCache {
    /// NSCache is thread-safe, the compiler just can't see it.
    nonisolated(unsafe) private static let cache = {
        let cache = NSCache<NSString, UIImage>()
        cache.totalCostLimit = 64 * 1024 * 1024
        return cache
    }()

    nonisolated private static func key(for url: URL, maxPixel: Int) -> NSString {
        "\(url.lastPathComponent)-\(maxPixel)" as NSString
    }

    /// A cover already decoded at this size, so a view can show it on its first frame.
    nonisolated static func cached(at url: URL, maxPixel: Int) -> UIImage? {
        cache.object(forKey: key(for: url, maxPixel: maxPixel))
    }

    @concurrent nonisolated static func image(at url: URL, maxPixel: Int) async -> UIImage? {
        let key = key(for: url, maxPixel: maxPixel)
        if let hit = cache.object(forKey: key) { return hit }
        do {
            let data = try Data(contentsOf: url)
            guard let image = ImageDownsampler.thumbnail(from: data, maxPixel: maxPixel) else { return nil }
            let cost = image.cgImage.map { $0.bytesPerRow * $0.height } ?? 0
            cache.setObject(image, forKey: key, cost: cost)
            return image
        } catch {
            AppLog.files.error("Cover read failed: \(error.localizedDescription, privacy: .public)")
            return nil
        }
    }
}
