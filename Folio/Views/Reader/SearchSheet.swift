import SwiftUI

struct SearchSheet: View {
    let isAvailable: Bool
    let search: (String) async -> [SearchHit]
    let onSelect: (SearchHit) -> Void

    @State private var query = ""
    @State private var hits: [SearchHit] = []
    @State private var isSearching = false
    @State private var hasSearched = false

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            SheetHeader(title: "Search in book")
            HStack {
                Image(systemName: "magnifyingglass").foregroundStyle(Color.inkSoft).accessibilityHidden(true)
                TextField("Search in book", text: $query)
                    .foregroundStyle(Color.ink)
                    .autocorrectionDisabled()
                    .submitLabel(.search)
            }
            .padding(.horizontal, 16)
            .frame(height: 48)
            .background(Color.cardCream, in: Capsule())
            Group {
                if !isAvailable {
                    ContentUnavailableView("Search isn't available", systemImage: "magnifyingglass", description: Text("This book can't be searched."))
                } else if isSearching {
                    ProgressView().tint(Color.ink)
                } else if hasSearched && hits.isEmpty {
                    ContentUnavailableView("No matches", systemImage: "magnifyingglass")
                } else {
                    results
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .padding(24)
        .readerSheetStyle()
        .task(id: query) { await run() }
    }

    private var results: some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 8) {
                ForEach(hits) { hit in
                    Button {
                        onSelect(hit)
                    } label: {
                        VStack(alignment: .leading, spacing: 4) {
                            if !hit.chapter.isEmpty {
                                Text(hit.chapter).font(.chip).foregroundStyle(Color.inkSoft)
                            }
                            Text(snippet(hit)).font(.body).foregroundStyle(Color.ink).multilineTextAlignment(.leading)
                        }
                        .padding(12)
                        .readerRow(minHeight: 48)
                    }
                }
                if hits.count >= BookSearch.hitLimit {
                    Text("Showing the first \(BookSearch.hitLimit) matches").font(.footnote).foregroundStyle(Color.inkSoft).padding(12)
                }
            }
        }
    }

    private func snippet(_ hit: SearchHit) -> AttributedString {
        var before = AttributedString(hit.before)
        var match = AttributedString(hit.match)
        match.font = .body.weight(.semibold)
        before.append(match)
        before.append(AttributedString(hit.after))
        return before
    }

    private func run() async {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard isAvailable, !trimmed.isEmpty else {
            hits = []
            hasSearched = false
            isSearching = false
            return
        }
        try? await Task.sleep(for: .milliseconds(250))
        guard !Task.isCancelled else { return }
        isSearching = true
        let found = await search(trimmed)
        guard !Task.isCancelled else { return }
        hits = found
        isSearching = false
        hasSearched = true
        UIAccessibility.post(notification: .announcement, argument: found.isEmpty ? "No matches" : "\(found.count) matches")
    }
}

#if DEBUG
    #Preview("Search") {
        Color.clear.sheet(isPresented: .constant(true)) {
            SearchSheet(isAvailable: true, search: { _ in PreviewData.searchHits }, onSelect: { _ in })
        }
    }

    #Preview("Dark, largest text") {
        Color.clear.sheet(isPresented: .constant(true)) {
            SearchSheet(isAvailable: true, search: { _ in PreviewData.searchHits }, onSelect: { _ in })
        }
        .preferredColorScheme(.dark)
        .dynamicTypeSize(.accessibility3)
    }
#endif
