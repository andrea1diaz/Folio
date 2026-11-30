import SwiftUI

/// What one source said about the book, with where and when it was read. With `filterLibrary`, a mood or tag shows the
/// library's books that have it.
struct BookDataCard: View {
    let snapshot: BookDataSnapshot
    var filterLibrary: ((LibraryFilter) -> Void)?

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                Text(snapshot.source.name).font(.rowTitle).foregroundStyle(Color.studioInk).accessibilityAddTraits(.isHeader)
                Text(fetchedText).font(.chip).foregroundStyle(Color.studioInkSoft)
            }
            if snapshot.isFound {
                if let score = snapshot.score { scoreRow(score) }
                if !snapshot.spice.isEmpty { spiceRow }
                if !snapshot.moods.isEmpty {
                    chips("Moods", snapshot.moods, kind: "mood") { LibraryFilter(moods: [$0]) }
                } else if snapshot.source == .hardcover {
                    Text("No moods found").font(.subheadline).foregroundStyle(Color.studioInkSoft)
                }
                if !snapshot.tags.isEmpty { chips("Tags", snapshot.tags, kind: "tag") { LibraryFilter(tags: [$0]) } }
                if !snapshot.warnings.isEmpty { chips("Content warnings", snapshot.warnings.map { "\($0.name) \($0.count)" }) }
            } else {
                Text("No data found").font(.subheadline).foregroundStyle(Color.studioInk)
            }
            actions
        }
        .studioCard(padding: 20)
        .accessibilityElement(children: .contain)
    }

    private var fetchedText: String {
        let day = snapshot.fetchedAt.formatted(date: .abbreviated, time: .omitted)
        return snapshot.isFound ? "Fetched \(day)" : "Checked \(day)"
    }

    private func scoreRow(_ score: Double) -> some View {
        let value = score.formatted(.number.precision(.fractionLength(1)))
        return HStack(spacing: 6) {
            Image(systemName: "star.fill").foregroundStyle(Color.studioGold).accessibilityHidden(true)
            Text(value).font(.rowTitle).foregroundStyle(Color.studioInk)
            if let count = snapshot.ratingsCount {
                Text("\(count.formatted()) ratings").font(.subheadline).foregroundStyle(Color.studioInkSoft)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Score \(value) of 5" + (snapshot.ratingsCount.map { " from \($0.formatted()) ratings" } ?? ""))
    }

    private var spiceRow: some View {
        VStack(alignment: .leading, spacing: 2) {
            Label(snapshot.spice, systemImage: "flame").font(.rowTitle).foregroundStyle(Color.studioInk)
            if !snapshot.spiceDetail.isEmpty {
                Text(snapshot.spiceDetail).font(.subheadline).foregroundStyle(Color.studioInkSoft)
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Spice: \(snapshot.spice). \(snapshot.spiceDetail)")
    }

    /// Read-only chips, or buttons that filter the library when there is a library to filter and a filter for the value.
    @ViewBuilder
    private func chips(_ title: String, _ values: [String], kind: String = "", filter: ((String) -> LibraryFilter)? = nil) -> some View {
        if let filterLibrary, let filter {
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.subheadline.weight(.semibold)).foregroundStyle(Color.studioInk).accessibilityAddTraits(.isHeader)
                FlowLayout(spacing: 4) {
                    ForEach(values, id: \.self) { value in
                        Button {
                            filterLibrary(filter(LibraryFacts.normalized(value)))
                        } label: {
                            TagChip(text: value).frame(minHeight: 44).contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .accessibilityHint("Shows the library's books with this \(kind)")
                    }
                }
            }
            .accessibilityElement(children: .contain)
        } else {
            VStack(alignment: .leading, spacing: 6) {
                Text(title).font(.subheadline.weight(.semibold)).foregroundStyle(Color.studioInk)
                FlowLayout { ForEach(values, id: \.self) { TagChip(text: $0) } }
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("\(title): \(values.joined(separator: ", "))")
        }
    }

    @ViewBuilder private var actions: some View {
        if let url = URL(string: snapshot.sourceURL), !snapshot.sourceURL.isEmpty {
            Link(destination: url) {
                Label("Open on \(snapshot.source.name)", systemImage: "arrow.up.right").studioPillLabel(lineWidth: 1)
            }
            .frame(maxWidth: .infinity, alignment: .trailing)
            .padding(.top, 8)
        }
    }
}

#if DEBUG
    #Preview("Cards") {
        ScrollView {
            VStack(spacing: 16) {
                BookDataCard(snapshot: PreviewData.fableSnapshot)
                BookDataCard(snapshot: PreviewData.hardcoverSnapshot, filterLibrary: { _ in })
                BookDataCard(snapshot: PreviewData.missingSnapshot)
            }
            .padding()
        }
        .background(Color.studioCream)
    }

    #Preview("Dark, largest text") {
        ScrollView {
            VStack(spacing: 16) {
                BookDataCard(snapshot: PreviewData.fableSnapshot)
                BookDataCard(snapshot: PreviewData.hardcoverSnapshot, filterLibrary: { _ in })
            }
            .padding()
        }
        .background(Color.studioCream)
        .preferredColorScheme(.dark)
        .dynamicTypeSize(.accessibility3)
    }
#endif
