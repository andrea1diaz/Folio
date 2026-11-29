import SwiftUI

/// The bar along the bottom while selecting: how many are ticked and what to do with them.
struct SelectionBar: View {
    let count: Int
    let total: Int
    let markFinished: () -> Void
    let markUnread: () -> Void
    let delete: () -> Void
    let toggleAll: () -> Void
    let done: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(count == 0 ? "Select books" : "\(count) selected").font(.cardTitle).foregroundStyle(Color.ink)
            FlowLayout(spacing: 8) {
                Group {
                    Button("Mark finished", systemImage: ReadingStatus.finished.symbol, action: markFinished)
                    Button("Mark unread", systemImage: ReadingStatus.unread.symbol, action: markUnread)
                    Button("Delete", systemImage: "trash", role: .destructive, action: delete)
                }
                .disabled(count == 0)
                Button(count == total ? "Deselect all" : "Select all", action: toggleAll)
                Button("Done", action: done)
            }
            .labelStyle(.titleAndIcon)
            .buttonStyle(SelectionBarButtonStyle())
        }
        .padding(.horizontal, 24)
        .padding(.vertical, 16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.cardCream.ignoresSafeArea(edges: .bottom))
    }
}

private struct SelectionBarButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .cardPillLabel()
            .opacity(configuration.isPressed || !isEnabled ? 0.5 : 1)
    }
}

#if DEBUG
    #Preview("Bar") {
        VStack {
            Spacer()
            SelectionBar(count: 3, total: 12, markFinished: {}, markUnread: {}, delete: {}, toggleAll: {}, done: {})
        }
        .background(Color.pageCream)
    }

    #Preview("Dark, largest text") {
        VStack {
            Spacer()
            SelectionBar(count: 12, total: 12, markFinished: {}, markUnread: {}, delete: {}, toggleAll: {}, done: {})
        }
        .background(Color.pageCream)
        .preferredColorScheme(.dark)
        .dynamicTypeSize(.accessibility3)
    }
#endif
