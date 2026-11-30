import SwiftUI

/// The tick on a cover while selecting: a filled ink circle with a check, or an empty ring.
struct SelectionMark: View {
    let isSelected: Bool

    var body: some View {
        ZStack {
            if isSelected {
                Image(systemName: "checkmark").font(.footnote.weight(.semibold)).foregroundStyle(Color.studioCream)
            }
        }
        .frame(width: 28, height: 28)
        .background(isSelected ? Color.studioInk : Color.studioCream, in: Circle())
        .overlay { Circle().strokeBorder(Color.studioInk, lineWidth: 2) }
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
        .background(Color.studioCream)
    }

    #Preview("Dark, largest text") {
        HStack(spacing: 16) {
            SelectionMark(isSelected: false)
            SelectionMark(isSelected: true)
        }
        .padding()
        .background(Color.studioCream)
        .preferredColorScheme(.dark)
        .dynamicTypeSize(.accessibility3)
    }
#endif
