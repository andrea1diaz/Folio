import SwiftUI

struct ReaderSettingsSheet: View {
    private var stored = StoredReaderSettings()

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            SheetHeader(title: "Reading settings")
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    card("Text size") { TextSizeStepper(fontSize: stored.fontSize) }
                    ReadingLookChoices(onCards: true)
                    card("Auto-turn every") { AutoTurnStepper(seconds: stored.autoTurnPace) }
                    Button(action: stored.reset) {
                        Label("Reset reading settings", systemImage: "arrow.counterclockwise").studioPillLabel()
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .padding(24)
        .frame(maxWidth: .infinity, alignment: .leading)
        .studioSheetStyle()
        .presentationDetents([.medium, .large])
    }

    private func card(_ title: String, @ViewBuilder content: () -> some View) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            StudioLabel(title, marked: true)
            content()
        }
        .studioCard(padding: 20)
    }
}

#if DEBUG
    #Preview("Reading settings") {
        Color.clear.sheet(isPresented: .constant(true)) { ReaderSettingsSheet() }
    }

    #Preview("Dark, largest text") {
        Color.clear.sheet(isPresented: .constant(true)) { ReaderSettingsSheet() }
            .preferredColorScheme(.dark)
            .dynamicTypeSize(.accessibility3)
    }
#endif
