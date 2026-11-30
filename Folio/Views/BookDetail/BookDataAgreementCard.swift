import SwiftUI

/// The tags and moods more than one source names for the book.
struct BookDataAgreementCard: View {
    let values: [String]

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Sources agree").font(.subheadline.weight(.semibold)).foregroundStyle(Color.studioInk)
            FlowLayout { ForEach(values, id: \.self) { TagChip(text: $0) } }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .studioCard(padding: 20)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Sources agree: \(values.joined(separator: ", "))")
    }
}

#if DEBUG
    #Preview("Agreement") {
        BookDataAgreementCard(values: PreviewData.agreedTags).padding().background(Color.studioCream)
    }

    #Preview("Dark, largest text") {
        BookDataAgreementCard(values: PreviewData.agreedTags)
            .padding()
            .background(Color.studioCream)
            .preferredColorScheme(.dark)
            .dynamicTypeSize(.accessibility3)
    }
#endif
