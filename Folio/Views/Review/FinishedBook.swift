import SwiftData
import SwiftUI

/// A book that was just finished, waiting for its rating and review.
struct FinishedBook: Identifiable {
    let session: ReadingSession
    let title: String

    var id: UUID { session.id }
}

extension View {
    /// Shows the rating and review sheet for a book that was just finished.
    func reviewSheet(for finished: Binding<FinishedBook?>) -> some View {
        modifier(FinishedBookReview(finished: finished))
    }
}

private struct FinishedBookReview: ViewModifier {
    @Binding var finished: FinishedBook?
    @Environment(\.modelContext) private var context

    func body(content: Content) -> some View {
        content.sheet(item: $finished) { item in
            ReviewSheet(
                heading: "You finished it", bookTitle: item.title, rating: item.session.stars, review: item.session.review,
                onSave: { rating, review in
                    ReadingLog.save(stars: rating, review: review, in: item.session, context: context)
                    finished = nil
                },
                onSkip: { finished = nil })
        }
    }
}
