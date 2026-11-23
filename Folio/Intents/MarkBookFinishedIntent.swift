import AppIntents
import SwiftData

struct MarkBookFinishedIntent: AppIntent {
    static let title: LocalizedStringResource = "Mark Book as Finished"
    static let description = IntentDescription("Marks the book you name, or the one you were reading, as finished.")
    static let openAppWhenRun = false

    @Parameter(title: "Book")
    var book: BookEntity?

    static var parameterSummary: some ParameterSummary {
        Summary("Mark \(\.$book) as finished")
    }

    @MainActor
    func perform() async throws -> some IntentResult & ProvidesDialog {
        let context = AppModelContainer.shared.mainContext
        guard let target = book.flatMap({ BookLookup.book(id: $0.id, context: context) }) ?? BookLookup.current(context: context) else {
            return .result(dialog: "You have no book in progress.")
        }
        guard target.status != .finished else { return .result(dialog: "\(target.title) is already finished.") }
        BookActions.setStatus(.finished, for: target, context: context)
        return .result(dialog: "Marked \(target.title) as finished. You can rate it from its details.")
    }
}
