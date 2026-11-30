import SwiftUI

/// A small uppercase typewriter label, on a lilac marker when it heads a section.
struct StudioLabel: View {
    let text: String
    var marked = false

    init(_ text: String, marked: Bool = false) {
        self.text = text
        self.marked = marked
    }

    var body: some View {
        Text(text)
            .font(.studioLabel)
            .textCase(.uppercase)
            .kerning(1)
            .foregroundStyle(marked ? Color.studioInk : Color.studioInkSoft)
            .padding(.horizontal, marked ? 4 : 0)
            .padding(.vertical, marked ? 1 : 0)
            .background(marked ? Color.studioLilac : .clear)
            .accessibilityAddTraits(marked ? .isHeader : [])
    }
}

#if DEBUG
    #Preview("Labels") {
        VStack(alignment: .leading, spacing: 12) {
            StudioLabel("Your reading", marked: true)
            StudioLabel("Fantasy · Romance · Dark")
        }
        .padding()
        .background(Color.studioCream)
    }

    #Preview("Dark, largest text") {
        VStack(alignment: .leading, spacing: 12) {
            StudioLabel("Your reading", marked: true)
            StudioLabel("Fantasy · Romance · Dark")
        }
        .padding()
        .background(Color.studioCream)
        .preferredColorScheme(.dark)
        .dynamicTypeSize(.accessibility3)
    }
#endif
