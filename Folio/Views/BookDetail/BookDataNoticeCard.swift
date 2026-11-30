import SwiftUI

/// A source that gave nothing to store: it needs a token, or couldn't be reached.
struct BookDataNoticeCard: View {
    let source: BookDataSource
    let message: String
    var actionTitle: String?
    var action: () -> Void = {}

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(source.name).font(.rowTitle).foregroundStyle(Color.studioInk).accessibilityAddTraits(.isHeader)
            Text(message).font(.subheadline).foregroundStyle(Color.studioInk)
            if let actionTitle {
                Button(action: action) {
                    Text(actionTitle).studioPillLabel()
                }
            }
        }
        .studioCard(padding: 20)
        .accessibilityElement(children: .contain)
    }
}

#if DEBUG
    #Preview("Notices") {
        VStack(spacing: 16) {
            BookDataNoticeCard(
                source: .hardcover, message: "Add your Hardcover token in Settings to get its data.", actionTitle: "Open Settings")
            BookDataNoticeCard(source: .fable, message: "Couldn't reach Fable. Pull down to try again.")
            BookDataNoticeCard(source: .hardcover, message: "Hardcover didn't accept the saved token. Paste it again in Settings.")
        }
        .padding()
        .background(Color.studioCream)
    }

    #Preview("Dark, largest text") {
        BookDataNoticeCard(source: .hardcover, message: "Add your Hardcover token in Settings to get its data.", actionTitle: "Open Settings")
            .padding()
            .background(Color.studioCream)
            .preferredColorScheme(.dark)
            .dynamicTypeSize(.accessibility3)
    }
#endif
