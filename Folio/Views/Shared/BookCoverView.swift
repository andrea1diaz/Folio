import SwiftUI

/// A book drawn like a little hardback in the studio look: an ink outlined spine in the cover's color, the cover, the
/// paper pages below it and a red ribbon while it is bookmarked or being read. Hidden from VoiceOver, since every place
/// that shows one already says the title.
struct BookCoverView: View {
    let title: String
    let coverURL: URL?
    let showsRibbon: Bool
    /// The cover's width in points, its height follows the book proportions.
    let width: CGFloat

    private let accent: Color
    private let placeholder: Color
    private let metrics: Metrics

    @State private var image: UIImage?

    /// Proportions of the book, all relative to its width: a rounded spine on the left, the cover,
    /// then the pages and a bottom band, with the right side cut open. Small books get a finer line, no page lines and,
    /// without a cover image, only the title's first letter.
    private struct Metrics {
        static let smallWidth: CGFloat = 96
        static let initialOnlyWidth: CGFloat = 60

        let spine: CGFloat
        let corner: CGFloat
        let coverCorner: CGFloat
        let top: CGFloat
        let coverHeight: CGFloat
        let pages: CGFloat
        let bottom: CGFloat
        let ribbonHang: CGFloat
        let line: CGFloat
        let showsPageLines: Bool
        let showsInitialOnly: Bool

        init(width: CGFloat) {
            spine = width * 0.085
            corner = width * 0.12
            coverCorner = min(CornerRadius.small, width * 0.06)
            top = width * 0.012
            coverHeight = width * 1.45
            pages = width * 0.13
            bottom = width * 0.045
            ribbonHang = width * 0.085
            line = width < Self.smallWidth ? StudioStroke.fine : StudioStroke.width
            showsPageLines = width >= Self.smallWidth
            showsInitialOnly = width < Self.initialOnlyWidth
        }

        var height: CGFloat { top + coverHeight + pages + bottom }
        /// From the cover's bottom edge to below the book, so the ribbon comes out from between the pages.
        var ribbonHeight: CGFloat { pages + bottom + ribbonHang }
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
        accent = accentRGB.map { Color(uiColor: UIColor(hex: UInt32($0))) } ?? .studioInkSoft
        placeholder = .studioCoverFace(accent)
        metrics = Metrics(width: width)
        _image = State(initialValue: coverURL.flatMap { CoverImageCache.cached(at: $0, maxPixel: Int(width * 3)) })
    }

    var body: some View {
        let spineShape = UnevenRoundedRectangle(topLeadingRadius: metrics.corner, bottomLeadingRadius: metrics.corner)
        let coverShape = UnevenRoundedRectangle(topLeadingRadius: metrics.coverCorner)
        ZStack(alignment: .topLeading) {
            spineShape
                .fill(accent)
                .overlay(spineShape.strokeBorder(Color.studioInk, lineWidth: metrics.line))
            VStack(alignment: .leading, spacing: 0) {
                cover
                    .frame(width: width - metrics.spine, height: metrics.coverHeight)
                    .clipShape(coverShape)
                    // Outside the image, so the outline never covers part of the cover.
                    .overlay(coverShape.inset(by: -metrics.line).strokeBorder(Color.studioInk, lineWidth: metrics.line))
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
                    .fill(Color.studioRed)
                    .overlay(Ribbon().stroke(Color.studioInk, lineWidth: StudioStroke.fine))
                    .frame(width: width * 0.17, height: metrics.ribbonHeight)
                    .padding(.trailing, width * 0.11)
                    .offset(y: metrics.ribbonHang)
            }
        }
        .padding(.bottom, metrics.ribbonHang)
        .accessibilityHidden(true)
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

    /// The pages seen from below, on paper with an ink edge, and two page lines on larger books.
    private var pagesEdge: some View {
        let shape = UnevenRoundedRectangle(topLeadingRadius: metrics.pages / 2, bottomLeadingRadius: metrics.pages / 2)
        return
            shape
            .fill(Color.studioPaper)
            .overlay(shape.strokeBorder(Color.studioInk, lineWidth: metrics.line))
            .overlay {
                if metrics.showsPageLines {
                    VStack(spacing: metrics.pages * 0.14) {
                        Rectangle().fill(Color.studioInkSoft).frame(height: StudioStroke.fine)
                        Rectangle().fill(Color.studioInkSoft).frame(height: StudioStroke.fine)
                    }
                    .padding(.horizontal, metrics.pages * 0.7)
                }
            }
    }

    @ViewBuilder private var cover: some View {
        if let image {
            Image(uiImage: image).resizable().scaledToFill()
        } else {
            ZStack {
                placeholder
                Rectangle()
                    .strokeBorder(Color.studioInk, lineWidth: StudioStroke.fine)
                    .padding(metrics.showsInitialOnly ? 4 : 6)
                Group {
                    if metrics.showsInitialOnly {
                        Text(title.prefix(1)).font(.studioHeading)
                    } else {
                        Text(title)
                            .font(.studioRowTitle)
                            .multilineTextAlignment(.center)
                            .lineLimit(4)
                            .minimumScaleFactor(0.6)
                            .padding(12)
                    }
                }
                .foregroundStyle(Color.studioInk)
            }
        }
    }
}

#if DEBUG
    private struct CoverSizes: View {
        var body: some View {
            VStack(alignment: .leading, spacing: 24) {
                HStack(alignment: .bottom, spacing: 16) {
                    BookCoverView(title: "Powerless", coverURL: nil, accentRGB: 0x7A3E4F, showsRibbon: true, width: 140)
                    BookCoverView(title: "Fourth Wing", coverURL: nil, accentRGB: 0x3E5C7A, showsRibbon: false, width: 140)
                    BookCoverView(title: "No accent", coverURL: nil, accentRGB: nil, showsRibbon: true, width: 96)
                }
                HStack(alignment: .bottom, spacing: 16) {
                    BookCoverView(title: "Powerless", coverURL: nil, accentRGB: 0x7A3E4F, showsRibbon: true, width: 48)
                    BookCoverView(title: "Fourth Wing", coverURL: nil, accentRGB: 0x3E5C7A, showsRibbon: false, width: 44)
                }
            }
            .padding()
            .background(Color.studioCream)
        }
    }

    #Preview("Covers") {
        CoverSizes()
    }

    #Preview("Dark, largest text") {
        CoverSizes()
            .preferredColorScheme(.dark)
            .dynamicTypeSize(.accessibility3)
    }
#endif
