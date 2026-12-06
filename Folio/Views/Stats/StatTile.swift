import SwiftUI

/// One number with its label and a line of context.
struct StatTile: View {
    let title: String
    let value: String
    let detail: String
    /// The value as VoiceOver should say it, when the screen shortens it.
    var spokenValue: String?

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            StudioLabel(title)
            Text(value).font(.studioNumber).foregroundStyle(Color.studioInk)
            Text(detail).font(.footnote).foregroundStyle(Color.studioInkSoft)
        }
        .frame(maxHeight: .infinity, alignment: .topLeading)
        .studioCard(padding: 16)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(title), \(spokenValue ?? value). \(detail)")
    }
}

extension StatTile {
    init(_ content: StatTileContent) {
        self.init(title: content.title, value: content.value, detail: content.detail, spokenValue: content.spokenValue)
    }

    /// One tile per content, for a row or a column of tiles.
    static func each(_ contents: [StatTileContent]) -> some View {
        ForEach(contents) { StatTile($0) }
    }
}

#if DEBUG
    #Preview("Tiles") {
        HStack(spacing: 12) {
            StatTile(title: "Days reading", value: "214", detail: "18 per book on average")
            StatTile(title: "Average rating", value: "4.1", detail: "from 9 rated books")
        }
        .fixedSize(horizontal: false, vertical: true)
        .padding()
        .background(Color.studioCream)
    }

    #Preview("Dark, largest text") {
        StatTile(title: "Days reading", value: "214", detail: "18 per book on average")
            .padding()
            .background(Color.studioCream)
            .preferredColorScheme(.dark)
            .dynamicTypeSize(.accessibility3)
    }
#endif
