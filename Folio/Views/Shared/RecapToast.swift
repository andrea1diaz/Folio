import SwiftUI

/// "24 min, 8 pages read" for a few seconds after the reader closes. Tap to dismiss.
struct RecapToast: View {
    let recap: SittingRecap

    var body: some View {
        Label(recap.message, systemImage: "book")
            .font(.rowTitle)
            .foregroundStyle(Color.ink)
            .padding(.horizontal, 20)
            .frame(minHeight: 48)
            .background(Color.cardCream, in: Capsule())
            .shadow(color: Color.ink.opacity(0.2), radius: 10, y: 4)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(recap.spokenMessage)
    }
}

extension View {
    /// Shows the recap over the bottom of the view, announces it, and clears it after a few seconds or a tap.
    func recapToast(_ recap: Binding<SittingRecap?>) -> some View {
        overlay(alignment: .bottom) {
            if let shown = recap.wrappedValue {
                RecapToast(recap: shown)
                    .padding(.bottom, 24)
                    .transition(.opacity)
                    .onTapGesture { recap.wrappedValue = nil }
                    .task(id: shown) {
                        UIAccessibility.post(notification: .announcement, argument: shown.spokenMessage)
                        try? await Task.sleep(for: .seconds(5))
                        guard !Task.isCancelled else { return }
                        withAnimation { recap.wrappedValue = nil }
                    }
            }
        }
    }
}

#if DEBUG
    #Preview("Recap") {
        RecapToast(recap: PreviewData.recap)
            .padding(40)
            .background(Color.pageCream)
    }

    #Preview("Dark, largest text") {
        RecapToast(recap: PreviewData.recap)
            .padding(40)
            .background(Color.pageCream)
            .preferredColorScheme(.dark)
            .dynamicTypeSize(.accessibility3)
    }
#endif
