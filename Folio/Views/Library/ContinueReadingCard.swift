import SwiftUI

/// The book to pick up again, with how far in you are. The whole card opens it.
struct ContinueReadingCard: View {
    let book: Book
    let open: (Book) -> Void

    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        Button {
            open(book)
        } label: {
            let layout = typeSize.isAccessibilitySize ? AnyLayout(VStackLayout(alignment: .leading, spacing: 16)) : AnyLayout(HStackLayout(spacing: 20))
            layout {
                BookCoverView(
                    title: book.title, coverURL: LibraryStorage.shared.coverURL(fileName: book.coverFileName),
                    accentRGB: book.accentRGB, showsRibbon: book.status == .reading, width: 96)
                VStack(alignment: .leading, spacing: 6) {
                    Text("Continue reading").font(.chip).foregroundStyle(Color.inkSoft)
                    Text(book.title).font(.cardTitle).foregroundStyle(Color.ink).lineLimit(2).multilineTextAlignment(.leading)
                    Text(book.authorLine).font(.footnote).foregroundStyle(Color.inkSoft).lineLimit(1)
                    ProgressView(value: book.progress).tint(Color.statusReading)
                    Text("\(Int((book.progress * 100).rounded()))% read").font(.chip).foregroundStyle(Color.inkSoft)
                    Text("Resume")
                        .font(.capsuleButton)
                        .foregroundStyle(Color.onAccent)
                        .padding(.horizontal, 20)
                        .frame(minHeight: 44)
                        .background(Color.accentCoral, in: Capsule())
                        .padding(.top, 6)
                }
            }
            .cardSurface()
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Continue reading, \(book.title), by \(book.authorLine), \(Int((book.progress * 100).rounded())) percent")
        .accessibilityHint("Opens the book")
    }
}

#if DEBUG
    #Preview("Continue") {
        ContinueReadingCard(book: PreviewData.samples[0], open: { _ in })
            .padding()
            .background(Color.pageCream)
    }

    #Preview("Dark, largest text") {
        ContinueReadingCard(book: PreviewData.samples[0], open: { _ in })
            .padding()
            .background(Color.pageCream)
            .preferredColorScheme(.dark)
            .dynamicTypeSize(.accessibility3)
    }
#endif
