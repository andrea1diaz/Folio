import AppIntents
import SwiftData

struct TimeLeftIntent: AppIntent {
    static let title: LocalizedStringResource = "Time Left in Book"
    static let description = IntentDescription("Tells how long the book you name, or the one you're reading, still needs at your pace.")
    static let openAppWhenRun = false

    @Parameter(title: "Book")
    var book: BookEntity?

    static var parameterSummary: some ParameterSummary {
        Summary("Time left in \(\.$book)")
    }

    @MainActor
    func perform() async throws -> some IntentResult & ProvidesDialog {
        let context = AppModelContainer.shared.mainContext
        let target = book.map { BookLookup.book(id: $0.id, context: context) } ?? BookLookup.current(context: context)
        guard let target else { return .result(dialog: "\(Self.missingBookDialog(wasNamed: book != nil))") }
        let pace = BookPace(ReadingDayStore.records(for: target.id, context: context))
        let dialog = Self.dialog(
            title: target.title, isFinished: target.status == .finished, secondsLeft: pace.secondsLeft(at: target.progress))
        return .result(dialog: "\(dialog)")
    }

    /// A named book that can't be found is said so, rather than answered for another book.
    nonisolated static func missingBookDialog(wasNamed: Bool) -> String {
        wasNamed ? "Folio couldn't find that book." : "You have no book in progress."
    }

    nonisolated static func dialog(title: String, isFinished: Bool, secondsLeft: Int?) -> String {
        if isFinished { return "\(title) is finished." }
        guard let secondsLeft else {
            return "Read \(BookPace.minimumPagesForTimeLeft) pages of \(title) in Folio and it can tell how long is left."
        }
        return "About \(ReadingDurationText.spoken(secondsLeft)) left in \(title) at your pace."
    }
}
