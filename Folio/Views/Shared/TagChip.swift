import SwiftUI

/// A read-only capsule for a tag or a content warning.
struct TagChip: View {
    let text: String

    var body: some View {
        Text(text)
            .font(.chip)
            .foregroundStyle(Color.ink)
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(Color.fieldCream, in: Capsule())
    }
}

#if DEBUG
    #Preview("Chip") {
        TagChip(text: "Fantasy").padding().background(Color.cardCream)
    }

    #Preview("Dark, largest text") {
        TagChip(text: "violence 181")
            .padding()
            .background(Color.cardCream)
            .preferredColorScheme(.dark)
            .dynamicTypeSize(.accessibility3)
    }
#endif
