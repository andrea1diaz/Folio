import SwiftUI

/// A row of capsule choices. The chosen one gets a checkmark as well as the fill, so it never relies on color alone.
struct ChoiceChips<Value: Hashable>: View {
    let options: [Value]
    let title: (Value) -> String
    @Binding var selection: Value

    var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 12) { chips }
            VStack(alignment: .leading, spacing: 12) { chips }
        }
    }

    private var chips: some View {
        ForEach(options, id: \.self) { option in
            let isSelected = option == selection
            Button {
                selection = option
            } label: {
                HStack(spacing: 6) {
                    if isSelected { Image(systemName: "checkmark").font(.caption.weight(.semibold)) }
                    Text(title(option)).font(.chip)
                }
                .foregroundStyle(isSelected ? Color.onAccent : Color.ink)
                .padding(.horizontal, 16)
                .frame(minHeight: 44)
                .background(isSelected ? Color.accentCoral : Color.fieldCream, in: Capsule())
            }
            .accessibilityAddTraits(isSelected ? .isSelected : [])
        }
    }
}

#if DEBUG
    #Preview("Chips") {
        ChoiceChips(options: ReaderTheme.allCases, title: \.title, selection: .constant(.sepia))
            .padding()
            .background(Color.cardCream)
    }

    #Preview("Dark, largest text") {
        ChoiceChips(options: ReaderTheme.allCases, title: \.title, selection: .constant(.sepia))
            .padding()
            .background(Color.cardCream)
            .preferredColorScheme(.dark)
            .dynamicTypeSize(.accessibility3)
    }
#endif
