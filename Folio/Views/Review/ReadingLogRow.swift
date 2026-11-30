import SwiftUI

/// One read-through in the reading log: when it was read, how long it took and the rating.
struct ReadingLogRow: View {
    let session: ReadingSession

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: session.isOpen ? "book" : "checkmark.circle")
                .foregroundStyle(Color.studioInk)
                .frame(width: 36, height: 36)
                .background(Color.studioCream, in: Circle())
                .overlay(Circle().strokeBorder(Color.studioInk, lineWidth: 1))
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.rowTitle).foregroundStyle(Color.studioInk)
                if session.stars > 0 {
                    Text(StarRating.description(for: session.stars)).font(.chip).foregroundStyle(Color.studioInkSoft)
                }
            }
            Spacer(minLength: 8)
        }
        .frame(minHeight: 32)
        .studioCard(padding: 12)
        .accessibilityElement(children: .combine)
    }

    private var title: String {
        guard let finished = session.finishedAt else {
            guard let started = session.startedAt else { return "Reading now" }
            return "Reading since \(started.formatted(date: .abbreviated, time: .omitted))"
        }
        let end = "Finished \(finished.formatted(date: .abbreviated, time: .omitted))"
        guard let days = ReadingLog.days(from: session.startedAt, to: finished) else { return end }
        return "\(end), \(days == 1 ? "1 day" : "\(days) days")"
    }
}

#if DEBUG
    #Preview("Log rows") {
        VStack(spacing: 8) {
            ReadingLogRow(session: PreviewData.ratedSession)
            ReadingLogRow(session: PreviewData.earlierSession)
            ReadingLogRow(session: PreviewData.openSession)
        }
        .padding()
        .background(Color.studioCream)
    }

    #Preview("Dark, largest text") {
        ReadingLogRow(session: PreviewData.ratedSession)
            .padding()
            .background(Color.studioCream)
            .preferredColorScheme(.dark)
            .dynamicTypeSize(.accessibility3)
    }
#endif
