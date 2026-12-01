import SwiftUI

/// The title and round close button every reader sheet starts with.
struct SheetHeader: View {
    let title: String
    /// What the close button does, dismissing the sheet unless a screen needs to react first.
    var onClose: (() -> Void)?

    @Environment(\.dismiss) private var dismiss

    var body: some View {
        HStack {
            Text(title).font(.studioHeading).foregroundStyle(Color.studioInk).accessibilityAddTraits(.isHeader)
            Spacer(minLength: 12)
            StudioCircleButton(systemImage: "xmark", label: "Close") {
                if let onClose { onClose() } else { dismiss() }
            }
        }
    }
}

#if DEBUG
    #Preview("Sheet header") {
        SheetHeader(title: "Contents")
            .padding()
            .background(Color.studioCream)
    }

    #Preview("Dark, largest text") {
        SheetHeader(title: "Reading settings")
            .padding()
            .background(Color.studioCream)
            .preferredColorScheme(.dark)
            .dynamicTypeSize(.accessibility3)
    }
#endif
