import SwiftData
import SwiftUI

/// A book's public data on the detail screen, from the screen's lookup: what the sources agree on and a card per source,
/// or why a source has nothing. The screen looks the book up when it opens and when the person pulls down.
struct BookDataSection: View {
    let lookup: BookDataLookup
    var filterLibrary: ((LibraryFilter) -> Void)?

    @State private var showsSettings = false

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            StudioLabel("Book info", marked: true)
            if !lookup.agreement.isEmpty { BookDataAgreementCard(values: lookup.agreement) }
            ForEach(BookDataSource.allCases, id: \.self) { source in card(for: source) }
            if lookup.isLoading {
                HStack(spacing: 8) {
                    ProgressView().tint(Color.studioInk)
                    Text("Looking up this book").font(.subheadline).foregroundStyle(Color.studioInkSoft)
                }
                .accessibilityElement(children: .combine)
            }
        }
        .sheet(isPresented: $showsSettings) { SettingsView() }
    }

    @ViewBuilder private func card(for source: BookDataSource) -> some View {
        if let snapshot = lookup.snapshots.first(where: { $0.source == source }) {
            BookDataCard(snapshot: snapshot, filterLibrary: filterLibrary)
        } else if lookup.notices[source] == .needsToken {
            BookDataNoticeCard(
                source: source, message: "Add your Hardcover token in Settings to get its data.", actionTitle: "Open Settings",
                action: { showsSettings = true })
        } else if lookup.notices[source] == .tokenRejected {
            BookDataNoticeCard(
                source: source, message: "Hardcover didn't accept the saved token. Paste it again in Settings.",
                actionTitle: "Open Settings", action: { showsSettings = true })
        } else if lookup.notices[source] == .failed {
            BookDataNoticeCard(source: source, message: "Couldn't reach \(source.name). Pull down to try again.")
        }
    }
}

#if DEBUG
    private struct BookDataSectionPreview: View {
        @Environment(\.modelContext) private var context
        @State private var lookup = BookDataLookup()

        var body: some View {
            ScrollView { BookDataSection(lookup: lookup).padding() }
                .background(Color.studioCream)
                .onAppear { lookup.load(PreviewData.samples[2], context: context) }
        }
    }

    #Preview("Book info") {
        BookDataSectionPreview().previewEnvironment()
    }

    #Preview("Dark, largest text") {
        BookDataSectionPreview()
            .previewEnvironment()
            .preferredColorScheme(.dark)
            .dynamicTypeSize(.accessibility3)
    }
#endif
