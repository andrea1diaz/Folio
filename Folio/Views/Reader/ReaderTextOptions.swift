import SwiftUI

/// The Aa popover over the reader: text size, page color, pages and the auto-turn pace, with the full reading settings one tap away.
struct ReaderTextOptions: View {
    let showAllSettings: () -> Void

    private var stored = StoredReaderSettings()

    init(showAllSettings: @escaping () -> Void) {
        self.showAllSettings = showAllSettings
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            TextSizeStepper(fontSize: stored.fontSize)
                .frame(maxWidth: .infinity)
            ReadingLookChoices(onCards: false)
            VStack(alignment: .leading, spacing: 12) {
                StudioLabel("Auto-turn every")
                AutoTurnStepper(seconds: stored.autoTurnPace).frame(maxWidth: .infinity)
            }
            Button(action: showAllSettings) {
                Label("More reading settings", systemImage: "chevron.right")
                    .labelStyle(.titleAndIcon)
                    .font(.capsuleButton)
                    .foregroundStyle(Color.studioInk)
                    .frame(maxWidth: .infinity, minHeight: 44)
            }
            .buttonStyle(.plain)
        }
        .padding(20)
        .frame(minWidth: 300)
        .presentationBackground(Color.studioCream)
        .presentationCompactAdaptation(.popover)
    }
}

#if DEBUG
    #Preview("Text options") {
        ReaderTextOptions(showAllSettings: {})
            .background(Color.studioCream)
    }

    #Preview("Dark, largest text") {
        ReaderTextOptions(showAllSettings: {})
            .background(Color.studioCream)
            .preferredColorScheme(.dark)
            .dynamicTypeSize(.accessibility3)
    }
#endif
