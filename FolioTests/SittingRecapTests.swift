import Testing

@testable import Folio

@MainActor
struct SittingRecapTests {
    @Test func aShortSittingGetsNoRecap() {
        #expect(!SittingRecap(seconds: 59, pages: 1).isWorthShowing)
        #expect(SittingRecap(seconds: 60, pages: 0).isWorthShowing)
    }

    @Test func pagesAreLeftOutWhenNoneWereTurned() {
        #expect(!SittingRecap(seconds: 600, pages: 0).message.contains("page"))
        #expect(SittingRecap(seconds: 600, pages: 1).message.hasSuffix("1 page read"))
        #expect(SittingRecap(seconds: 600, pages: 8).spokenMessage.hasSuffix("8 pages read"))
    }
}
