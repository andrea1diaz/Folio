import SwiftUI

/// The title and round close button every reader sheet starts with.
struct SheetHeader: View {
    let title: String
    /// What the close button does, dismissing the sheet unless a screen needs to react first.
    var onClose: (() -> Void)?

    @Environment(\.dismiss) private var dismiss

    var body: some View {
        HStack {
            Text(title).font(.cardTitle).foregroundStyle(Color.ink).accessibilityAddTraits(.isHeader)
            Spacer(minLength: 12)
            ReaderCircleButton(systemImage: "xmark", label: "Close", size: 44, font: .subheadline.weight(.semibold)) {
                if let onClose { onClose() } else { dismiss() }
            }
        }
    }
}

#if DEBUG
    #Preview("Sheet header") {
        SheetHeader(title: "Contents")
            .padding()
            .background(Color.pageCream)
    }

    #Preview("Dark, largest text") {
        SheetHeader(title: "Reading settings")
            .padding()
            .background(Color.pageCream)
            .preferredColorScheme(.dark)
            .dynamicTypeSize(.accessibility3)
    }
#endif
