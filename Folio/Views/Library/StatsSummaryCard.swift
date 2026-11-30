import SwiftUI

/// The week at a glance under Continue reading: time per day, the streak and the year's books. The whole card opens the stats.
struct StatsSummaryCard: View {
    let summary: StatsSummary
    let open: () -> Void

    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        Button(action: open) {
            let layout =
                typeSize.isAccessibilitySize
                ? AnyLayout(VStackLayout(alignment: .leading, spacing: 16)) : AnyLayout(HStackLayout(alignment: .center, spacing: 24))
            layout {
                VStack(alignment: .leading, spacing: 6) {
                    HStack {
                        StudioLabel("This week", marked: true)
                        Spacer(minLength: 8)
                        Image(systemName: "chevron.right").font(.chip).foregroundStyle(Color.studioInkSoft)
                    }
                    if summary.hasReadingThisWeek {
                        Text(ReadingDurationText.short(summary.weekSeconds)).font(.studioHeading).foregroundStyle(Color.studioInk)
                    } else {
                        Text("Read a few pages and your week shows up here").font(.subheadline).foregroundStyle(Color.studioInk)
                    }
                    if summary.streak.current > 0 {
                        Label("\(summary.streak.current) day streak", systemImage: "flame").font(.chip).foregroundStyle(Color.studioInk)
                    }
                    Label(summary.booksLine, systemImage: summary.goalReached ? "checkmark.seal" : "book.closed")
                        .font(.chip).foregroundStyle(Color.studioInk)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                // Capped so the bars keep their shape across a wide iPad.
                WeekActivityChart(week: summary.week).frame(maxWidth: 360).accessibilityHidden(true)
            }
            .studioCard(padding: 20)
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(summary.spokenDescription)
        .accessibilityHint("Opens reading stats")
        .accessibilityAddTraits(.isButton)
    }
}

#if DEBUG
    #Preview("Summary") {
        VStack(spacing: 16) {
            StatsSummaryCard(summary: PreviewData.summary, open: {})
            StatsSummaryCard(summary: PreviewData.emptySummary, open: {})
        }
        .padding()
        .background(Color.studioCream)
    }

    #Preview("Dark, largest text") {
        ScrollView {
            StatsSummaryCard(summary: PreviewData.summary, open: {}).padding()
        }
        .background(Color.studioCream)
        .preferredColorScheme(.dark)
        .dynamicTypeSize(.accessibility3)
    }
#endif
