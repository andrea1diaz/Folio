import SwiftData
import SwiftUI

struct ContentView: View {
    @Environment(\.horizontalSizeClass) private var sizeClass
    @Environment(\.modelContext) private var context
    @State private var section: LibrarySection = .all
    @State private var importSession = ImportSession()

    var body: some View {
        let isRegular = sizeClass == .regular
        NavigationStack {
            // One library view whose rail moves from the side to the bottom, so a resize keeps its search and open book.
            LibraryView(section: $section)
                .safeAreaInset(edge: .leading, spacing: 0) {
                    if isRegular { SectionRail(selection: $section, isVertical: true) }
                }
                .safeAreaInset(edge: .bottom, spacing: 0) {
                    if !isRegular { SectionRail(selection: $section, isVertical: false) }
                }
                .background(Color.studioCream.ignoresSafeArea())
                .toolbar(.hidden, for: .navigationBar)
        }
        .environment(importSession)
        .onOpenURL { url in
            Task { await importSession.importFiles([url], context: context) }
        }
    }
}

#if DEBUG
    #Preview("iPad") {
        ContentView().previewEnvironment()
    }
#endif
