import SwiftUI

/// The reader's round buttons for contents, search, bookmark, annotations, auto-turn and the Aa text options.
struct ReaderBottomBar: View {
    let isBookmarked: Bool
    let showContents: () -> Void
    let showSearch: () -> Void
    let toggleBookmark: () -> Void
    let showAnnotations: () -> Void
    let showSettings: () -> Void
    let isAutoTurning: Bool
    let isAutoTurnPaused: Bool
    @Binding var autoTurnSeconds: Int
    let toggleAutoTurn: () -> Void
    /// Tells the reader the Aa popover is open, so auto-turn waits while the text or pace changes.
    let holdAutoTurn: (Bool) -> Void

    @State private var showsTextOptions = false
    /// "More reading settings" waits until the popover is gone, so the sheet isn't presented over it.
    @State private var opensSettingsAfterPopover = false

    var body: some View {
        HStack(spacing: 16) {
            button("list.bullet", "Contents", action: showContents)
            button("magnifyingglass", "Search in book", action: showSearch)
            button(isBookmarked ? "bookmark.fill" : "bookmark", "Bookmark", isFilled: isBookmarked, action: toggleBookmark)
                .accessibilityValue(isBookmarked ? "Bookmarked" : "")
            button("highlighter", "Annotations", action: showAnnotations)
            button("timer", "Auto-turn", isFilled: isAutoTurning, action: toggleAutoTurn)
                .accessibilityValue(autoTurnValue())
                .contextMenu {
                    Picker("Turn every", selection: $autoTurnSeconds) {
                        ForEach(AutoTurnPace.menuChoices(including: autoTurnSeconds), id: \.self) {
                            Text("Every \(AutoTurnPace.label($0))").tag($0)
                        }
                    }
                }
            button("textformat.size", "Text options") { showsTextOptions = true }
                .popover(isPresented: $showsTextOptions, arrowEdge: .bottom) {
                    ReaderTextOptions {
                        opensSettingsAfterPopover = true
                        showsTextOptions = false
                    }
                    .onDisappear {
                        guard opensSettingsAfterPopover else { return }
                        opensSettingsAfterPopover = false
                        showSettings()
                    }
                }
        }
        .onChange(of: showsTextOptions) { holdAutoTurn($1) }
        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
    }

    private func autoTurnValue() -> String {
        guard isAutoTurning else { return "Off" }
        return "On, " + AutoTurnPace.spokenStatus(autoTurnSeconds, isPaused: isAutoTurnPaused).lowercased()
    }

    private func button(_ systemImage: String, _ label: String, isFilled: Bool = false, action: @escaping () -> Void) -> some View {
        StudioCircleButton(systemImage: systemImage, label: label, isFilled: isFilled, action: action)
            .hoverEffect()
            .help(label)
            .accessibilityShowsLargeContentViewer()
    }
}

#if DEBUG
    #Preview("Bottom bar, auto-turn off") {
        ReaderBottomBar(
            isBookmarked: true, showContents: {}, showSearch: {}, toggleBookmark: {}, showAnnotations: {}, showSettings: {},
            isAutoTurning: false, isAutoTurnPaused: false, autoTurnSeconds: .constant(45), toggleAutoTurn: {},
            holdAutoTurn: { _ in }
        )
        .padding()
        .background(Color.studioCream)
    }

    #Preview("Dark, largest text, auto-turn on") {
        ReaderBottomBar(
            isBookmarked: true, showContents: {}, showSearch: {}, toggleBookmark: {}, showAnnotations: {}, showSettings: {},
            isAutoTurning: true, isAutoTurnPaused: false, autoTurnSeconds: .constant(45), toggleAutoTurn: {},
            holdAutoTurn: { _ in }
        )
        .padding()
        .background(Color.studioCream)
        .preferredColorScheme(.dark)
        .dynamicTypeSize(.accessibility3)
    }
#endif
