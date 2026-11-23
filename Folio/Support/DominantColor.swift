import CoreGraphics

/// A book's accent color, picked once from its cover so a cover's spine matches it.
enum DominantColor {
    /// The cover's colorful average, darkened a little so the spine reads as a spine, as `0xRRGGBB`.
    /// Grey and white areas count for little, so a white background doesn't win over the artwork.
    nonisolated static func rgb(of image: CGImage) -> Int? {
        let size = 16
        var pixels = [UInt8](repeating: 0, count: size * size * 4)
        let drawn = pixels.withUnsafeMutableBytes { buffer -> Bool in
            guard
                let context = CGContext(
                    data: buffer.baseAddress, width: size, height: size, bitsPerComponent: 8, bytesPerRow: size * 4,
                    space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)
            else { return false }
            context.interpolationQuality = .medium
            context.draw(image, in: CGRect(x: 0, y: 0, width: size, height: size))
            return true
        }
        guard drawn else { return nil }

        var red = 0.0
        var green = 0.0
        var blue = 0.0
        var total = 0.0
        for offset in stride(from: 0, to: pixels.count, by: 4) {
            let r = Double(pixels[offset]) / 255
            let g = Double(pixels[offset + 1]) / 255
            let b = Double(pixels[offset + 2]) / 255
            let weight = 0.05 + (max(r, g, b) - min(r, g, b))
            red += r * weight
            green += g * weight
            blue += b * weight
            total += weight
        }
        guard total > 0 else { return nil }
        let darken = 0.8
        func channel(_ sum: Double) -> Int { Int((sum / total * darken * 255).rounded()) }
        return channel(red) << 16 | channel(green) << 8 | channel(blue)
    }
}
