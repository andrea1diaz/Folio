import SwiftUI

/// The sage band at the top of the stats: the title, since when the person has been reading, and sharing the recap.
struct StatsHeader: View {
    /// "Reading since March 2025", empty before anything was read.
    let subtitle: String
    let recap: StatsRecap?

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            VStack(alignment: .leading, spacing: 6) {
                Text("Reading stats").font(.studioTitle).foregroundStyle(Color.studioInk).accessibilityAddTraits(.isHeader)
                if !subtitle.isEmpty { StudioLabel(subtitle) }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            if let recap {
                ShareLink(item: recap, preview: SharePreview(recap.title)) {
                    StudioCircleLabel(systemImage: "square.and.arrow.up")
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Share a recap image")
            }
        }
        .frame(maxWidth: 720)
        .padding(.horizontal, 24)
        .padding(.top, 8)
        .padding(.bottom, 28)
        .frame(maxWidth: .infinity)
        .studioBand()
    }
}

#if DEBUG
    #Preview("Header") {
        VStack {
            StatsHeader(subtitle: "Reading since March 2025", recap: PreviewData.statsRecap)
            Spacer()
        }
        .background(Color.studioCream)
    }

    #Preview("Dark, largest text") {
        VStack {
            StatsHeader(subtitle: "Reading since March 2025", recap: PreviewData.statsRecap)
            Spacer()
        }
        .background(Color.studioCream)
        .preferredColorScheme(.dark)
        .dynamicTypeSize(.accessibility3)
    }
#endif
