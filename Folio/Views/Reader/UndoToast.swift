import SwiftUI

/// "Deleted" with an Undo button, shown for a few seconds after something is removed.
struct UndoToast: View {
    let message: String
    let onUndo: () -> Void

    var body: some View {
        HStack(spacing: 16) {
            Text(message).font(.studioRowTitle).foregroundStyle(Color.studioInk)
            Button(action: onUndo) {
                Text("Undo").studioPillLabel(filled: true, lineWidth: 1)
            }
            .buttonStyle(.plain)
        }
        .padding(.leading, 20)
        .padding(.trailing, 8)
        .padding(.vertical, 8)
        .studioOutlined(Capsule(), fill: .studioPaper)
    }
}

extension View {
    /// Shows the undo toast over the bottom of the view while something deleted can be brought back, and clears it after a while.
    /// Only one view at a time should be active, so the message is announced and timed once.
    func undoToast(
        _ annotations: ReaderAnnotations?, bottomPadding: CGFloat, isActive: Bool = true, onUndo: @escaping () -> Void = {}
    ) -> some View {
        overlay(alignment: .bottom) {
            if isActive, let annotations, let deleted = annotations.store.lastDeleted {
                UndoToast(
                    message: deleted.message,
                    onUndo: {
                        annotations.undoDelete()
                        onUndo()
                    }
                )
                .padding(.bottom, bottomPadding)
                .transition(.opacity)
                .task(id: annotations.store.undoToken) {
                    UIAccessibility.post(notification: .announcement, argument: deleted.message)
                    try? await Task.sleep(for: .seconds(6))
                    guard !Task.isCancelled else { return }
                    annotations.store.dismissUndo()
                }
            }
        }
    }
}

#if DEBUG
    #Preview("Toast") {
        UndoToast(message: "Highlight deleted", onUndo: {})
            .padding(40)
            .background(Color.studioCream)
    }

    #Preview("Dark, largest text") {
        UndoToast(message: "Bookmark removed", onUndo: {})
            .padding(40)
            .background(Color.studioCream)
            .preferredColorScheme(.dark)
            .dynamicTypeSize(.accessibility3)
    }
#endif
