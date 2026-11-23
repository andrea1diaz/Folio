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
                ProgressView().tint(Color.ink).frame(maxWidth: .infinity, maxHeight: .infinity)
            } else if entries.isEmpty {
                ContentUnavailableView("No table of contents", systemImage: "list.bullet", description: Text("This book has no table of contents."))
                    .frame(maxHeight: .infinity)
            } else {
                ScrollView {
                    LazyVStack(alignment: .leading, spacing: 8) {
                        let currentID = entries.first { $0.href == currentHref }?.id
                        ForEach(entries) { entry in row(entry, isCurrent: entry.id == currentID) }
                    }
                }
            }
        }
        .padding(24)
        .readerSheetStyle()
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
                    .foregroundStyle(isCurrent ? Color.onAccent : Color.ink)
                    .frame(width: 36, height: 36)
                    .background(isCurrent ? Color.accentCoral : Color.fieldCream, in: Circle())
                    .accessibilityHidden(true)
                Text(entry.title)
                    .font(.rowTitle)
                    .foregroundStyle(Color.ink)
                    .multilineTextAlignment(.leading)
                Spacer(minLength: 8)
                Image(systemName: "chevron.right").font(.caption.weight(.semibold)).foregroundStyle(Color.inkSoft).accessibilityHidden(true)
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
