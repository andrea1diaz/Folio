import SwiftUI

/// The tick on a cover while selecting: a filled coral circle with a check, or an empty ring.
struct SelectionMark: View {
    let isSelected: Bool

    var body: some View {
        ZStack {
            if isSelected {
                Image(systemName: "checkmark").font(.footnote.weight(.bold)).foregroundStyle(Color.onAccent)
            }
        }
        .frame(width: 28, height: 28)
        .background(isSelected ? Color.accentCoral : Color.cardCream, in: Circle())
        .overlay { Circle().strokeBorder(isSelected ? Color.accentCoral : Color.inkSoft, lineWidth: 2) }
        .accessibilityHidden(true)
    }
}

#if DEBUG
    #Preview("Marks") {
        HStack(spacing: 16) {
            SelectionMark(isSelected: false)
            SelectionMark(isSelected: true)
        }
        .padding()
        .background(Color.pageCream)
    }

    #Preview("Dark, largest text") {
        HStack(spacing: 16) {
            SelectionMark(isSelected: false)
            SelectionMark(isSelected: true)
        }
        .padding()
        .background(Color.pageCream)
        .preferredColorScheme(.dark)
        .dynamicTypeSize(.accessibility3)
    }
#endif
