import SwiftUI

/// One number with its label and a line of context.
struct StatTile: View {
    let title: String
    let value: String
    let detail: String
    /// The value as VoiceOver should say it, when the screen shortens it.
    var spokenValue: String?

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title).font(.chip).foregroundStyle(Color.inkSoft)
            Text(value).font(.cardTitle).foregroundStyle(Color.ink)
            Text(detail).font(.caption).foregroundStyle(Color.inkSoft)
        }
        .cardSurface()
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(title), \(spokenValue ?? value). \(detail)")
    }
}

extension StatTile {
    init(_ content: StatTileContent) {
        self.init(title: content.title, value: content.value, detail: content.detail, spokenValue: content.spokenValue)
    }
}

#if DEBUG
    #Preview("Tiles") {
        HStack(spacing: 12) {
            StatTile(title: "Days reading", value: "214", detail: "18 per book on average")
            StatTile(title: "Average rating", value: "4.1", detail: "from 9 rated books")
        }
        .padding()
        .background(Color.pageCream)
    }

    #Preview("Dark, largest text") {
        StatTile(title: "Days reading", value: "214", detail: "18 per book on average")
            .padding()
            .background(Color.pageCream)
            .preferredColorScheme(.dark)
            .dynamicTypeSize(.accessibility3)
    }
#endif
