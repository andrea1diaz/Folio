import SwiftUI

struct SearchSheet: View {
    let isAvailable: Bool
    let search: (String) async -> [SearchHit]
    let onSelect: (SearchHit) -> Void

    @State private var query = ""
    @State private var hits: [SearchHit] = []
    @State private var isSearching = false
    @State private var hasSearched = false
    @FocusState private var isFocused: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            SheetHeader(title: "Search in book")
            StudioSearchField(prompt: "Search in book", text: $query, isFocused: $isFocused)
            Group {
                if !isAvailable {
                    ContentUnavailableView("Search isn't available", systemImage: "magnifyingglass", description: Text("This book can't be searched."))
                } else if isSearching {
                    ProgressView().tint(Color.studioInk)
                } else if hasSearched && hits.isEmpty {
                    ContentUnavailableView(
                        "No matches", systemImage: "magnifyingglass",
                        description: Text("Try a shorter word, or check the spelling."))
                } else {
                    results
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .padding(24)
        .studioSheetStyle()
        .task(id: query) { await run() }
        .onAppear { isFocused = true }
    }

    private var results: some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 8) {
                ForEach(hits) { hit in
                    Button {
                        onSelect(hit)
                    } label: {
                        VStack(alignment: .leading, spacing: 4) {
                            HStack(spacing: 8) {
                                if !hit.chapter.isEmpty { Text(hit.chapter).lineLimit(1) }
                                if let position = hit.position { Text(position, format: .percent.precision(.fractionLength(0))) }
                            }
                            .font(.chip)
                            .foregroundStyle(Color.studioInkSoft)
                            Text(snippet(hit)).font(.body).foregroundStyle(Color.studioInk).multilineTextAlignment(.leading)
                        }
                        .padding(12)
                        .readerRow(minHeight: 48)
                    }
                }
                if hits.count >= BookSearch.hitLimit {
                    Text("Showing the first \(BookSearch.hitLimit) matches").font(.footnote).foregroundStyle(Color.studioInkSoft).padding(12)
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
