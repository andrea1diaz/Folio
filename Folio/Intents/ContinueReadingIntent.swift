import AppIntents
import SwiftData

struct ContinueReadingIntent: AppIntent {
    static let title: LocalizedStringResource = "Continue Reading"
    static let description = IntentDescription("Opens the book you were reading, or the one you name.")
    static let openAppWhenRun = true

    @Parameter(title: "Book")
    var book: BookEntity?

    static var parameterSummary: some ParameterSummary {
        Summary("Continue reading \(\.$book)")
    }

    @MainActor
    func perform() async throws -> some IntentResult & ProvidesDialog {
        let context = AppModelContainer.shared.mainContext
        guard let target = book.flatMap({ BookLookup.book(id: $0.id, context: context) }) ?? BookLookup.current(context: context) else {
            return .result(dialog: "You have no book in progress.")
        }
        AppRouter.shared.bookToOpen = target.id
        return .result(dialog: "Opening \(target.title).")
    }
}
