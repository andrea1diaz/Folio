import SwiftUI

/// The page color and pages choices, on outlined cards in the reading settings sheet or plain in the Aa popover.
struct ReadingLookChoices: View {
    let onCards: Bool

    private var stored = StoredReaderSettings()

    init(onCards: Bool) {
        self.onCards = onCards
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            section("Page color") { ChoiceChips(options: ReaderTheme.allCases, title: \.title, selection: stored.theme) }
            section("Pages") { ChoiceChips(options: PageLayout.allCases, title: \.title, selection: stored.layout) }
        }
    }

    @ViewBuilder private func section(_ title: String, @ViewBuilder content: () -> some View) -> some View {
        if onCards {
            VStack(alignment: .leading, spacing: 14) {
                StudioLabel(title, marked: true)
                content()
            }
            .studioCard(padding: 20)
        } else {
            VStack(alignment: .leading, spacing: 12) {
                StudioLabel(title)
                content()
            }
        }
    }
}

#if DEBUG
    #Preview("Look choices") {
        ReadingLookChoices(onCards: true)
            .padding()
            .background(Color.studioCream)
    }

    #Preview("Dark, largest text") {
        ReadingLookChoices(onCards: false)
            .padding()
            .background(Color.studioCream)
            .preferredColorScheme(.dark)
            .dynamicTypeSize(.accessibility3)
    }
#endif
