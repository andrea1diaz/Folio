import SwiftUI

/// A source that gave nothing to store: it needs a token, or couldn't be reached.
struct BookDataNoticeCard: View {
    let source: BookDataSource
    let message: String
    var actionTitle: String?
    var action: () -> Void = {}

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(source.name).font(.rowTitle).foregroundStyle(Color.ink).accessibilityAddTraits(.isHeader)
            Text(message).font(.subheadline).foregroundStyle(Color.ink)
            if let actionTitle {
                Button(action: action) {
                    Text(actionTitle).cardPillLabel()
                }
            }
        }
        .cardSurface()
        .accessibilityElement(children: .contain)
    }
}

#if DEBUG
    #Preview("Notices") {
        VStack(spacing: 16) {
            BookDataNoticeCard(
                source: .hardcover, message: "Add your Hardcover token in Settings to get its data.", actionTitle: "Open Settings")
            BookDataNoticeCard(source: .fable, message: "Couldn't reach Fable. Try Refresh in a moment.")
            BookDataNoticeCard(source: .openLibrary, message: "Not checked yet. Tap Refresh.")
        }
        .padding()
        .background(Color.pageCream)
    }

    #Preview("Dark, largest text") {
        BookDataNoticeCard(source: .hardcover, message: "Add your Hardcover token in Settings to get its data.", actionTitle: "Open Settings")
            .padding()
            .background(Color.pageCream)
            .preferredColorScheme(.dark)
            .dynamicTypeSize(.accessibility3)
    }
#endif
