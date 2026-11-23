import Testing

@testable import Folio

@MainActor
struct ReadingProgressTests {
    @Test func startingAnUnreadBookMakesItReading() {
        #expect(ReadingProgress.status(current: .unread, progress: 0.02) == .reading)
    }

    @Test func openingWithoutMovingChangesNothing() {
        #expect(ReadingProgress.status(current: .unread, progress: 0) == .unread)
        #expect(ReadingProgress.status(current: .reading, progress: 0) == .reading)
    }

    @Test func aFinishedBookStaysFinishedWhenReread() {
        #expect(ReadingProgress.status(current: .finished, progress: 0.3) == .finished)
    }
}
