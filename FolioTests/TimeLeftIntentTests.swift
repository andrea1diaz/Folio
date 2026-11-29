import Testing

@testable import Folio

@MainActor
struct TimeLeftIntentTests {
    @Test func aBookNamedButNotFoundIsSaidSo() {
        #expect(TimeLeftIntent.missingBookDialog(wasNamed: true) == "Folio couldn't find that book.")
        #expect(TimeLeftIntent.missingBookDialog(wasNamed: false) == "You have no book in progress.")
    }

    @Test func theAnswerFollowsWhatIsKnown() {
        #expect(TimeLeftIntent.dialog(title: "A", isFinished: true, secondsLeft: 600) == "A is finished.")
        #expect(TimeLeftIntent.dialog(title: "A", isFinished: false, secondsLeft: nil).hasPrefix("Read 20 pages of A"))
        #expect(TimeLeftIntent.dialog(title: "A", isFinished: false, secondsLeft: 7200).hasSuffix("left in A at your pace."))
    }
}
