import SwiftUI

/// The book's latest review on the detail screen, or an invitation to write one.
struct ReviewCard: View {
    /// The latest finished read-through, nil when none has been recorded.
    let session: ReadingSession?
    let onEdit: () -> Void

    private var hasContent: Bool {
        guard let session else { return false }
        return session.stars > 0 || !session.review.isEmpty
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            StudioLabel("Your review", marked: true)
            if let session, hasContent {
                VStack(alignment: .leading, spacing: 8) {
                    if session.stars > 0 { RatingStars(rating: session.stars) }
                    if !session.review.isEmpty {
                        Text(session.review).font(.subheadline).foregroundStyle(Color.studioInk)
                    }
                    if let finished = session.finishedAt {
                        Text(dates(started: session.startedAt, finished: finished)).font(.chip).foregroundStyle(Color.studioInkSoft)
                    }
                }
                .accessibilityElement(children: .combine)
            }
            Button(action: onEdit) {
                Label(hasContent ? "Edit review" : "Rate this book", systemImage: hasContent ? "pencil" : "star")
                    .studioPillLabel(filled: !hasContent)
            }
        }
        .studioCard(padding: 20)
    }

    private func dates(started: Date?, finished: Date) -> String {
        let end = "Finished \(finished.formatted(date: .abbreviated, time: .omitted))"
        guard let started else { return end }
        guard let days = ReadingLog.days(from: started, to: finished) else { return end }
        return "Started \(started.formatted(date: .abbreviated, time: .omitted)). \(end), \(days == 1 ? "1 day" : "\(days) days")."
    }
}

#if DEBUG
    #Preview("Review card") {
        VStack(spacing: 16) {
            ReviewCard(session: PreviewData.ratedSession, onEdit: {})
            ReviewCard(session: nil, onEdit: {})
        }
        .padding()
        .background(Color.studioCream)
    }

    #Preview("Dark, largest text") {
        ReviewCard(session: PreviewData.ratedSession, onEdit: {})
            .padding()
            .background(Color.studioCream)
            .preferredColorScheme(.dark)
            .dynamicTypeSize(.accessibility3)
    }
#endif
