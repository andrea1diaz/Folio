import SwiftUI

/// The tags and moods more than one source names for the book.
struct BookDataAgreementCard: View {
    let values: [String]

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Sources agree").font(.subheadline.weight(.semibold)).foregroundStyle(Color.ink)
            FlowLayout { ForEach(values, id: \.self) { TagChip(text: $0) } }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardSurface()
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Sources agree: \(values.joined(separator: ", "))")
    }
}

#if DEBUG
    #Preview("Agreement") {
        BookDataAgreementCard(values: PreviewData.agreedTags).padding().background(Color.pageCream)
    }

    #Preview("Dark, largest text") {
        BookDataAgreementCard(values: PreviewData.agreedTags)
            .padding()
            .background(Color.pageCream)
            .preferredColorScheme(.dark)
            .dynamicTypeSize(.accessibility3)
    }
#endif
