import SwiftUI

/// What one source said about the book, with where and when it was read.
struct BookDataCard: View {
    let snapshot: BookDataSnapshot

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                Text(snapshot.source.name).font(.rowTitle).foregroundStyle(Color.ink).accessibilityAddTraits(.isHeader)
                Text(fetchedText).font(.chip).foregroundStyle(Color.inkSoft)
            }
            if snapshot.isFound {
                if let score = snapshot.score { scoreRow(score) }
                if !snapshot.spice.isEmpty { spiceRow }
                if !snapshot.tags.isEmpty { chips("Tags", snapshot.tags) }
                if !snapshot.warnings.isEmpty { chips("Content warnings", snapshot.warnings.map { "\($0.name) \($0.count)" }) }
                if let url = URL(string: snapshot.sourceURL), !snapshot.sourceURL.isEmpty { openLink(url) }
            } else {
                Text("No data found").font(.subheadline).foregroundStyle(Color.ink)
            }
        }
        .cardSurface()
        .accessibilityElement(children: .contain)
    }

    private var fetchedText: String {
        let day = snapshot.fetchedAt.formatted(date: .abbreviated, time: .omitted)
        return snapshot.isFound ? "Fetched \(day)" : "Checked \(day)"
    }

    private func scoreRow(_ score: Double) -> some View {
        let value = score.formatted(.number.precision(.fractionLength(1)))
        return HStack(spacing: 6) {
            Image(systemName: "star.fill").foregroundStyle(Color.accentCoral).accessibilityHidden(true)
            Text(value).font(.rowTitle).foregroundStyle(Color.ink)
            if let count = snapshot.ratingsCount {
                Text("\(count.formatted()) ratings").font(.subheadline).foregroundStyle(Color.inkSoft)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Score \(value) of 5" + (snapshot.ratingsCount.map { " from \($0.formatted()) ratings" } ?? ""))
    }

    private var spiceRow: some View {
        VStack(alignment: .leading, spacing: 2) {
            Label(snapshot.spice, systemImage: "flame").font(.rowTitle).foregroundStyle(Color.ink)
            if !snapshot.spiceDetail.isEmpty {
                Text(snapshot.spiceDetail).font(.subheadline).foregroundStyle(Color.inkSoft)
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Spice: \(snapshot.spice). \(snapshot.spiceDetail)")
    }

    private func chips(_ title: String, _ values: [String]) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title).font(.subheadline.weight(.semibold)).foregroundStyle(Color.ink)
            FlowLayout { ForEach(values, id: \.self) { TagChip(text: $0) } }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(title): \(values.joined(separator: ", "))")
    }

    private func openLink(_ url: URL) -> some View {
        Link(destination: url) {
            Label("Open on \(snapshot.source.name)", systemImage: "arrow.up.right").cardPillLabel()
        }
    }
}

#if DEBUG
    #Preview("Cards") {
        ScrollView {
            VStack(spacing: 16) {
                BookDataCard(snapshot: PreviewData.fableSnapshot)
                BookDataCard(snapshot: PreviewData.openLibrarySnapshot)
                BookDataCard(snapshot: PreviewData.missingSnapshot)
            }
            .padding()
        }
        .background(Color.pageCream)
    }

    #Preview("Dark, largest text") {
        ScrollView {
            BookDataCard(snapshot: PreviewData.fableSnapshot).padding()
        }
        .background(Color.pageCream)
        .preferredColorScheme(.dark)
        .dynamicTypeSize(.accessibility3)
    }
#endif
