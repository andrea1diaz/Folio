import SwiftUI

/// A row of outlined cells with a big number and a small label each, stacked at the largest text sizes.
struct ReadingStrip: View {
    struct Item: Identifiable {
        let value: String
        let label: String
        let spoken: String

        var id: String { label }
    }

    let items: [Item]

    var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 0) { cells(divider: Rectangle().frame(width: StudioStroke.width)) }
            VStack(spacing: 0) { cells(divider: Rectangle().frame(height: StudioStroke.width)) }
        }
        .foregroundStyle(Color.studioInk)
        .background(Color.studioPaper, in: RoundedRectangle(cornerRadius: CornerRadius.inner))
        .overlay(RoundedRectangle(cornerRadius: CornerRadius.inner).strokeBorder(Color.studioInk, lineWidth: StudioStroke.width))
    }

    private func cells(divider: some View) -> some View {
        ForEach(Array(items.enumerated()), id: \.element.id) { index, item in
            if index > 0 { divider.foregroundStyle(Color.studioInk) }
            VStack(alignment: .leading, spacing: 2) {
                Text(item.value).font(.studioNumber).foregroundStyle(Color.studioInk)
                StudioLabel(item.label)
            }
            .padding(12)
            .frame(maxWidth: .infinity, alignment: .leading)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(item.spoken)
        }
    }
}

#if DEBUG
    #Preview("Strip") {
        ReadingStrip(items: PreviewData.readingStrip).padding().background(Color.studioCream)
    }

    #Preview("Dark, largest text") {
        ReadingStrip(items: PreviewData.readingStrip)
            .padding()
            .background(Color.studioCream)
            .preferredColorScheme(.dark)
            .dynamicTypeSize(.accessibility3)
    }
#endif
