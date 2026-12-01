import SwiftUI

struct ContentsSheet: View {
    let load: () async -> [ContentsEntry]
    let currentHref: String?
    let onSelect: (ContentsEntry) -> Void

    @State private var entries: [ContentsEntry] = []
    @State private var isLoading = true

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            SheetHeader(title: "Contents")
            if isLoading {
                ProgressView().tint(Color.studioInk).frame(maxWidth: .infinity, maxHeight: .infinity)
            } else if entries.isEmpty {
                ContentUnavailableView("No table of contents", systemImage: "list.bullet", description: Text("This book has no table of contents."))
                    .frame(maxHeight: .infinity)
            } else {
                let currentID = entries.first { $0.href == currentHref }?.id
                ScrollViewReader { proxy in
                    ScrollView {
                        LazyVStack(alignment: .leading, spacing: 8) {
                            ForEach(entries) { entry in row(entry, isCurrent: entry.id == currentID) }
                        }
                    }
                    .onAppear { if let currentID { proxy.scrollTo(currentID, anchor: .center) } }
                }
            }
        }
        .padding(24)
        .studioSheetStyle()
        .task {
            entries = await load()
            isLoading = false
        }
    }

    /// Chapters can share one file, so only the first entry for the file being read is marked.
    private func row(_ entry: ContentsEntry, isCurrent: Bool) -> some View {
        Button {
            onSelect(entry)
        } label: {
            HStack(spacing: 12) {
                Image(systemName: isCurrent ? "bookmark.fill" : "book.pages")
                    .font(.subheadline)
                    .foregroundStyle(Color.studioInk)
                    .frame(width: 36, height: 36)
                    .studioOutlined(Circle(), fill: isCurrent ? Color.studioSage : Color.studioCream, lineWidth: 1)
                    .accessibilityHidden(true)
                Text(entry.title)
                    .font(.studioRowTitle)
                    .foregroundStyle(Color.studioInk)
                    .multilineTextAlignment(.leading)
                Spacer(minLength: 8)
                Image(systemName: "chevron.right").font(.caption.weight(.semibold)).foregroundStyle(Color.studioInkSoft).accessibilityHidden(true)
            }
            .padding(.leading, CGFloat(entry.depth) * 20 + 12)
            .padding(.trailing, 16)
            .padding(.vertical, 8)
            .readerRow(minHeight: 56)
        }
        .accessibilityValue(isCurrent ? "Current chapter" : "")
    }
}

#if DEBUG
    #Preview("Contents") {
        Color.clear.sheet(isPresented: .constant(true)) {
            ContentsSheet(load: { PreviewData.contents }, currentHref: "ch2.xhtml", onSelect: { _ in })
        }
    }

    #Preview("Dark, largest text") {
        Color.clear.sheet(isPresented: .constant(true)) {
            ContentsSheet(load: { PreviewData.contents }, currentHref: "ch2.xhtml", onSelect: { _ in })
        }
        .preferredColorScheme(.dark)
        .dynamicTypeSize(.accessibility3)
    }
#endif
