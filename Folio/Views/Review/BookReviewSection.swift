import SwiftData
import SwiftUI

/// The review card and the reading log of one book, for the detail screen.
struct BookReviewSection: View {
    let book: Book
    /// Changes when the review was edited elsewhere on the screen, so the card reloads.
    var refreshID = 0

    @Environment(\.modelContext) private var context
    @State private var sessions: [ReadingSession] = []
    @State private var editing: ReadingSession?

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            if book.status == .finished {
                ReviewCard(session: sessions.first { !$0.isOpen }, onEdit: edit)
            }
            if sessions.count > 1 {
                StudioLabel("Reading log", marked: true)
                VStack(spacing: 8) {
                    ForEach(sessions) { ReadingLogRow(session: $0) }
                }
            }
        }
        .task(id: "\(book.status.rawValue)-\(refreshID)") { reload() }
        .sheet(item: $editing) { session in
            ReviewSheet(
                heading: "Your review", bookTitle: book.title, rating: session.stars, review: session.review,
                onSave: { rating, review in
                    ReadingLog.save(stars: rating, review: review, in: session, context: context)
                    close()
                },
                onSkip: close)
        }
    }

    private func edit() {
        editing = ReadingLog.latestFinishedOrRecord(for: book, context: context)
    }

    private func close() {
        editing = nil
        reload()
    }

    private func reload() {
        sessions = ReadingLog.sessions(for: book.id, context: context)
    }
}

#if DEBUG
    #Preview("Finished and reread") {
        NavigationStack {
            ScrollView { BookReviewSection(book: PreviewData.samples[2]).padding() }.background(Color.studioCream)
        }
        .previewEnvironment()
    }
#endif
