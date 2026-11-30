import SwiftData
import SwiftUI

/// A book that was just finished, or a finished book opened to rate again, waiting for its rating and review.
struct FinishedBook: Identifiable {
    let session: ReadingSession
    let title: String
    var heading = "You finished it"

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
                heading: item.heading, bookTitle: item.title, rating: item.session.stars, review: item.session.review,
                onSave: { rating, review in
                    ReadingLog.save(stars: rating, review: review, in: item.session, context: context)
                    finished = nil
                },
                onSkip: { finished = nil })
        }
    }
}
