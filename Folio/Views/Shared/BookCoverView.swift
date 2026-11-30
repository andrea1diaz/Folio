import SwiftUI

/// A book drawn like a little hardback: a rounded colored spine, the cover, the pages below it and
/// a gold ribbon while it is bookmarked or being read.
struct BookCoverView: View {
    let title: String
    let coverURL: URL?
    let showsRibbon: Bool
    /// The cover's width in points, its height follows the book proportions.
    let width: CGFloat

    private let accent: Color
    private let metrics: Metrics

    @State private var image: UIImage?

    /// Proportions of the book, all relative to its width: a rounded spine on the left, the cover,
    /// then the pages and a bottom band, with the right side cut open.
    private struct Metrics {
        let spine: CGFloat
        let corner: CGFloat
        let top: CGFloat
        let coverHeight: CGFloat
        let pages: CGFloat
        let bottom: CGFloat
        let ribbonHang: CGFloat

        init(width: CGFloat) {
            spine = width * 0.085
            corner = width * 0.12
            top = width * 0.012
            coverHeight = width * 1.45
            pages = width * 0.13
            bottom = width * 0.045
            ribbonHang = width * 0.085
        }

        var height: CGFloat { top + coverHeight + pages + bottom }
    }

    /// How tall a cover of that width is drawn.
    static func height(forWidth width: CGFloat) -> CGFloat {
        Metrics(width: width).height
    }

    init(title: String, coverURL: URL?, accentRGB: Int?, showsRibbon: Bool, width: CGFloat) {
        self.title = title
        self.coverURL = coverURL
        self.showsRibbon = showsRibbon
        self.width = width
        accent = accentRGB.map { Color(uiColor: UIColor(hex: UInt32($0))) } ?? .inkSoft
        metrics = Metrics(width: width)
        _image = State(initialValue: coverURL.flatMap { CoverImageCache.cached(at: $0, maxPixel: Int(width * 3)) })
    }

    var body: some View {
        ZStack(alignment: .topLeading) {
            UnevenRoundedRectangle(topLeadingRadius: metrics.corner, bottomLeadingRadius: metrics.corner)
                .fill(accent)
            VStack(alignment: .leading, spacing: 0) {
                cover
                    .frame(width: width - metrics.spine, height: metrics.coverHeight)
                    .clipShape(UnevenRoundedRectangle(topLeadingRadius: CornerRadius.small))
                    .padding(.leading, metrics.spine)
                    .padding(.top, metrics.top)
                pagesEdge
                    .frame(height: metrics.pages)
                    .padding(.leading, metrics.spine * 0.55)
            }
        }
        .frame(width: width, height: metrics.height, alignment: .topLeading)
        .overlay(alignment: .bottomTrailing) {
            if showsRibbon {
                Ribbon()
                    .fill(Color.bookmarkGold)
                    .frame(width: width * 0.17, height: width * 0.32)
                    .padding(.trailing, width * 0.11)
                    .offset(y: metrics.ribbonHang)
                    .accessibilityHidden(true)
            }
        }
        .padding(.bottom, metrics.ribbonHang)
        .task(id: coverURL) {
            guard let coverURL else {
                image = nil
                return
            }
            let maxPixel = Int(width * 3)
            if let cached = CoverImageCache.cached(at: coverURL, maxPixel: maxPixel) {
                image = cached
            } else {
                image = await CoverImageCache.image(at: coverURL, maxPixel: maxPixel)
            }
        }
    }

    /// The pages seen from below, with two faint page lines.
    private var pagesEdge: some View {
        UnevenRoundedRectangle(topLeadingRadius: metrics.pages / 2, bottomLeadingRadius: metrics.pages / 2)
            .fill(Color.fieldCream)
            .overlay {
                VStack(spacing: metrics.pages * 0.14) {
                    Capsule().fill(Color.ink.opacity(0.1)).frame(height: 1)
                    Capsule().fill(Color.ink.opacity(0.1)).frame(height: 1)
                }
                .padding(.horizontal, metrics.pages * 0.7)
            }
    }

    @ViewBuilder private var cover: some View {
        if let image {
            Image(uiImage: image).resizable().scaledToFill()
        } else {
            ZStack {
                accent.mix(with: Color.fieldCream, by: 0.75)
                Text(title)
                    .font(.rowTitle)
                    .foregroundStyle(Color.ink)
                    .multilineTextAlignment(.center)
                    .padding(8)
            }
        }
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
