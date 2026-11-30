import SwiftUI

/// A read-only outlined capsule for a tag, a mood or a content warning, sage when it leads.
struct TagChip: View {
    let text: String
    var isLead = false

    var body: some View {
        Text(text)
            .font(.chip)
            .foregroundStyle(Color.studioInk)
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(isLead ? Color.studioSage : Color.studioCream, in: Capsule())
            .overlay(Capsule().strokeBorder(Color.studioInk, lineWidth: 1))
    }
}

#if DEBUG
    #Preview("Chip") {
        TagChip(text: "Fantasy").padding().background(Color.studioPaper)
    }

    #Preview("Dark, largest text") {
        TagChip(text: "violence 181")
            .padding()
            .background(Color.studioPaper)
            .preferredColorScheme(.dark)
            .dynamicTypeSize(.accessibility3)
    }
#endif
