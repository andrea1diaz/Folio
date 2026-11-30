import SwiftUI

/// Small book tiles that scroll sideways: the sections that hold books, then the most common moods and tags.
/// A section tile switches to it, a mood or tag tile filters the library by it.
struct LibraryCategoryRow: View {
    let categories: [LibraryCategory]
    let choose: (LibraryCategory) -> Void

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            LazyHStack(alignment: .top, spacing: 14) {
                ForEach(categories) { category in
                    Button {
                        choose(category)
                    } label: {
                        tile(category)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("\(category.title), ^[\(category.count) book](inflect: true)")
                    .accessibilityHint(hint(category))
                }
            }
        }
        .scrollClipDisabled()
    }

    private func tile(_ category: LibraryCategory) -> some View {
        VStack(spacing: 8) {
            ZStack(alignment: .leading) {
                RoundedRectangle(cornerRadius: CornerRadius.small)
                    .fill(fill(category))
                Rectangle().fill(Color.studioInk).frame(width: StudioStroke.width).padding(.leading, 9)
                Image(systemName: symbol(category))
                    .font(.body)
                    .foregroundStyle(Color.studioInk)
                    .frame(maxWidth: .infinity)
                    .padding(.leading, 9)
            }
            .frame(width: 52, height: 64)
            .overlay(RoundedRectangle(cornerRadius: CornerRadius.small).strokeBorder(Color.studioInk, lineWidth: StudioStroke.width))
            Text(category.title)
                .font(.studioLabel)
                .foregroundStyle(Color.studioInk)
                .lineLimit(2)
                .multilineTextAlignment(.center)
            Text("\(category.count)").font(.studioLabel).foregroundStyle(Color.studioInkSoft)
        }
        .frame(width: 84)
    }

    private func fill(_ category: LibraryCategory) -> Color {
        switch category.kind {
        case .section: .studioSage
        case .mood: .studioLilac
        case .tag: .studioSky
        }
    }

    private func symbol(_ category: LibraryCategory) -> String {
        switch category.kind {
        case .section(let section): section.symbol
        case .mood: "theatermasks"
        case .tag: "tag"
        }
    }

    private func hint(_ category: LibraryCategory) -> String {
        switch category.kind {
        case .section: "Shows this section"
        case .mood, .tag: "Filters the library"
        }
    }
}

#if DEBUG
    #Preview("Categories") {
        LibraryCategoryRow(categories: PreviewData.categories, choose: { _ in })
            .padding()
            .background(Color.studioCream)
    }

    #Preview("Dark, largest text") {
        LibraryCategoryRow(categories: PreviewData.categories, choose: { _ in })
            .padding()
            .background(Color.studioCream)
            .preferredColorScheme(.dark)
            .dynamicTypeSize(.accessibility3)
    }
#endif
