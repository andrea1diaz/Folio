import SwiftUI

/// The moods and tags most common among the period's finished books, each with how many books carry it.
struct StatsTraitsCard: View {
    let traits: StatsTraits

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            StudioLabel("Moods and tags", marked: true)
            if !traits.moods.isEmpty { row(traits.moods, fill: .studioLilac, name: \.sentenceCased) }
            if !traits.tags.isEmpty { row(traits.tags, fill: .studioSky, name: \.capitalized) }
        }
        .studioCard(padding: 20)
    }

    private func row(_ counts: [StatsTraits.Count], fill: Color, name: KeyPath<String, String>) -> some View {
        FlowLayout(spacing: 8) {
            ForEach(counts) { count in
                HStack(spacing: 6) {
                    Text(count.name[keyPath: name]).font(.chip)
                    Text("\(count.books)").font(.studioLabel)
                }
                .foregroundStyle(Color.studioInk)
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .studioOutlined(Capsule(), fill: fill, lineWidth: 1)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("\(count.name[keyPath: name]), ^[\(count.books) book](inflect: true)")
            }
        }
    }
}

#if DEBUG
    #Preview("Moods and tags") {
        StatsTraitsCard(traits: PreviewData.statsTraits)
            .padding()
            .background(Color.studioCream)
    }

    #Preview("Dark, largest text") {
        StatsTraitsCard(traits: PreviewData.statsTraits)
            .padding()
            .background(Color.studioCream)
            .preferredColorScheme(.dark)
            .dynamicTypeSize(.accessibility3)
    }
#endif
