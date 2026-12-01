import CoreGraphics
import Testing

@testable import Folio

@MainActor
struct ReaderScrubberTests {
    @Test func aFingerOnTheTrackGivesItsShareOfTheBook() {
        #expect(ReaderScrubber.progression(atX: 0, width: 400) == 0)
        #expect(ReaderScrubber.progression(atX: 100, width: 400) == 0.25)
        #expect(ReaderScrubber.progression(atX: 400, width: 400) == 1)
    }

    @Test func aFingerPastEitherEndStaysInTheBook() {
        #expect(ReaderScrubber.progression(atX: -30, width: 400) == 0)
        #expect(ReaderScrubber.progression(atX: 450, width: 400) == 1)
        #expect(ReaderScrubber.progression(atX: 10, width: 0) == 0)
    }
}
