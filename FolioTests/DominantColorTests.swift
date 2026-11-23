import Testing
import UIKit

@testable import Folio

@MainActor
struct DominantColorTests {
    private func solid(_ color: UIColor) throws -> CGImage {
        let image = UIGraphicsImageRenderer(size: CGSize(width: 40, height: 60)).image { context in
            color.setFill()
            context.fill(CGRect(x: 0, y: 0, width: 40, height: 60))
        }
        return try #require(image.cgImage)
    }

    @Test func aRedCoverGivesARedAccent() throws {
        let cover = try solid(.red)
        let rgb = try #require(DominantColor.rgb(of: cover))

        #expect(rgb >> 16 > 150)
        #expect((rgb >> 8) & 0xFF < 20)
        #expect(rgb & 0xFF < 20)
    }

    @Test func colorfulArtworkWinsOverAWhiteBackground() throws {
        let image = UIGraphicsImageRenderer(size: CGSize(width: 40, height: 60)).image { context in
            UIColor.white.setFill()
            context.fill(CGRect(x: 0, y: 0, width: 40, height: 60))
            UIColor.blue.setFill()
            context.fill(CGRect(x: 0, y: 0, width: 40, height: 20))
        }

        let cgImage = try #require(image.cgImage)
        let rgb = try #require(DominantColor.rgb(of: cgImage))

        #expect(rgb & 0xFF > rgb >> 16 & 0xFF)
    }
}
