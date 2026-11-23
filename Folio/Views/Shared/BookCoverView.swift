import SwiftUI

/// A book drawn as a little 3D book: the cover on the front, a spine and page edge in the
/// book's accent color, and a gold ribbon while it is bookmarked or being read.
struct BookCoverView: View {
    let title: String
    let coverURL: URL?
    let showsRibbon: Bool
    /// The cover's width in points, its height follows the book proportions.
    let width: CGFloat

    private let accent: Color
    private let spine: CGFloat
    private let pages: CGFloat
    private let coverHeight: CGFloat

    @State private var image: UIImage?

    init(title: String, coverURL: URL?, accentRGB: Int?, showsRibbon: Bool, width: CGFloat) {
        self.title = title
        self.coverURL = coverURL
        self.showsRibbon = showsRibbon
        self.width = width
        accent = accentRGB.map { Color(uiColor: UIColor(hex: UInt32($0))) } ?? .inkSoft
        spine = width * 0.06
        pages = width * 0.1
        coverHeight = width * 1.45
        _image = State(initialValue: coverURL.flatMap { CoverImageCache.cached(at: $0, maxPixel: Int(width * 3)) })
    }

    var body: some View {
        ZStack(alignment: .bottomTrailing) {
            RoundedRectangle(cornerRadius: CornerRadius.inner).fill(accent)
            VStack(spacing: 0) {
                cover
                    .frame(height: coverHeight)
                    .clipShape(UnevenRoundedRectangle(topLeadingRadius: CornerRadius.small, topTrailingRadius: CornerRadius.small))
                Capsule().fill(Color.fieldCream).frame(height: pages * 0.45).padding(.horizontal, spine).frame(height: pages)
            }
            .padding(.leading, spine)
            if showsRibbon {
                Ribbon()
                    .fill(Color.bookmarkGold)
                    .frame(width: width * 0.14, height: width * 0.2)
                    .padding(.trailing, width * 0.1)
                    .offset(y: width * 0.03)
                    .accessibilityHidden(true)
            }
        }
        .frame(width: width, height: coverHeight + pages)
        .task(id: coverURL) {
            guard let coverURL, image == nil else { return }
            image = await CoverImageCache.image(at: coverURL, maxPixel: Int(width * 3))
        }
    }

    @ViewBuilder private var cover: some View {
        if let image {
            Image(uiImage: image).resizable().scaledToFill()
        } else {
            ZStack {
                accent.opacity(0.35)
                Text(title)
                    .font(.rowTitle)
                    .foregroundStyle(Color.ink)
                    .multilineTextAlignment(.center)
                    .padding(8)
            }
        }
    }
}

/// A bookmark ribbon with a notched bottom.
private nonisolated struct Ribbon: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.midX, y: rect.maxY - rect.height * 0.28))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
        path.closeSubpath()
        return path
    }
}

#if DEBUG
    #Preview("Covers") {
        HStack(spacing: 16) {
            BookCoverView(title: "Powerless", coverURL: nil, accentRGB: 0x7A3E4F, showsRibbon: true, width: 140)
            BookCoverView(title: "Fourth Wing", coverURL: nil, accentRGB: 0x3E5C7A, showsRibbon: false, width: 140)
            BookCoverView(title: "No accent", coverURL: nil, accentRGB: nil, showsRibbon: true, width: 140)
        }
        .padding()
        .background(Color.pageCream)
    }

    #Preview("Dark, largest text") {
        BookCoverView(title: "A very long title that has to wrap", coverURL: nil, accentRGB: 0x7A3E4F, showsRibbon: true, width: 140)
            .padding()
            .background(Color.pageCream)
            .preferredColorScheme(.dark)
            .dynamicTypeSize(.accessibility3)
    }
#endif
