import SwiftUI

struct ReaderSettingsSheet: View {
    private var stored = StoredReaderSettings()
    @AppStorage(AppearanceSetting.storageKey) private var appearance = AppearanceSetting.light

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            SheetHeader(title: "Reading settings")
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    card("Text size") { sizeControls }
                    card("Page color") { ChoiceChips(options: ReaderTheme.allCases, title: \.title, selection: stored.theme) }
                    card("Pages") { ChoiceChips(options: PageLayout.allCases, title: \.title, selection: stored.layout) }
                    card("Folio appearance") { ChoiceChips(options: AppearanceSetting.allCases, title: \.title, selection: $appearance) }
                    Button(action: stored.reset) {
                        Label("Reset reading settings", systemImage: "arrow.counterclockwise")
                            .font(.capsuleButton)
                            .foregroundStyle(Color.ink)
                            .padding(.horizontal, 20)
                            .frame(minHeight: 48)
                            .background(Color.cardCream, in: Capsule())
                    }
                }
            }
        }
        .padding(24)
        .frame(maxWidth: .infinity, alignment: .leading)
        .readerSheetStyle()
        .presentationDetents([.medium, .large])
    }

    private var sizeControls: some View {
        HStack(spacing: 12) {
            stepButton("Smaller text", systemImage: "minus", delta: -ReaderSettings.fontSizeStep)
            Text(ReaderSettings.clamped(stored.fontSize.wrappedValue), format: .percent.precision(.fractionLength(0)))
                .font(.cardTitle)
                .foregroundStyle(Color.ink)
                .frame(minWidth: 80)
            stepButton("Larger text", systemImage: "plus", delta: ReaderSettings.fontSizeStep)
        }
    }

    private func stepButton(_ label: String, systemImage: String, delta: Double) -> some View {
        ReaderCircleButton(systemImage: systemImage, label: label, fill: .fieldCream) {
            stored.fontSize.wrappedValue = ReaderSettings.clamped(stored.fontSize.wrappedValue + delta)
        }
    }

    private func card(_ title: String, @ViewBuilder content: () -> some View) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            Text(title).font(.rowTitle).foregroundStyle(Color.ink)
            content()
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.cardCream, in: RoundedRectangle(cornerRadius: CornerRadius.card))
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
