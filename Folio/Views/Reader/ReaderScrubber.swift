import SwiftUI

/// A track through the whole book with a tick at each chapter. Dragging shows where the thumb would land and
/// lets go there on release. VoiceOver moves it in 5% steps.
struct ReaderScrubber: View {
    let progress: Double
    let chapterStarts: [Double]
    let chapterTitle: (Double) -> String
    let onCommit: (Double) -> Void

    @State private var dragged: Double?
    /// Where the thumb was let go, held until the reader reports the new place so the thumb doesn't snap back.
    @State private var released: Double?

    private static let trackHeight: CGFloat = 4
    private static let thumbSize: CGFloat = 18
    private static let voiceOverStep = 0.05
    /// Half the bubble's widest size, so it stays inside the track at either end.
    private static let bubbleHalfWidth: CGFloat = 90
    private static let bubbleLift: CGFloat = -22
    private static let releaseTimeout = Duration.seconds(2)

    /// The place 0 to 1 through the book under a finger at `x` on a track `width` wide.
    static func progression(atX x: CGFloat, width: CGFloat) -> Double {
        guard width > 0 else { return 0 }
        return min(max(Double(x / width), 0), 1)
    }

    var body: some View {
        let shown = dragged ?? released ?? progress
        GeometryReader { geometry in
            let width = geometry.size.width
            ZStack(alignment: .leading) {
                Capsule().fill(Color.studioPaper)
                    .overlay(Capsule().strokeBorder(Color.studioInk, lineWidth: 1))
                    .frame(height: Self.trackHeight + 2)
                Capsule().fill(Color.studioGold)
                    .frame(width: max(width * shown, Self.trackHeight), height: Self.trackHeight + 2)
                ForEach(chapterStarts, id: \.self) { start in
                    Rectangle().fill(Color.studioInkSoft).frame(width: 1, height: 10).offset(x: width * start)
                }
                Circle().fill(Color.studioCream)
                    .overlay(Circle().strokeBorder(Color.studioInk, lineWidth: StudioStroke.width))
                    .frame(width: Self.thumbSize, height: Self.thumbSize)
                    .offset(x: width * shown - Self.thumbSize / 2)
            }
            .frame(maxHeight: .infinity)
            .contentShape(Rectangle())
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { dragged = Self.progression(atX: $0.location.x, width: width) }
                    .onEnded { _ in
                        if let dragged {
                            released = dragged
                            onCommit(dragged)
                        }
                        dragged = nil
                    }
            )
            .overlay(alignment: .topLeading) {
                if let dragged {
                    bubble(dragged)
                        .position(
                            x: min(max(width * dragged, Self.bubbleHalfWidth), max(width - Self.bubbleHalfWidth, Self.bubbleHalfWidth)),
                            y: Self.bubbleLift)
                }
            }
        }
        .frame(height: 44)
        .onChange(of: progress) { released = nil }
        .task(id: released) {
            guard released != nil else { return }
            try? await Task.sleep(for: Self.releaseTimeout)
            guard !Task.isCancelled else { return }
            released = nil
        }
        .accessibilityElement()
        .accessibilityLabel("Place in book")
        .accessibilityValue(spokenValue(progress))
        .accessibilityAdjustableAction { direction in
            switch direction {
            case .increment: onCommit(min(progress + Self.voiceOverStep, 1))
            case .decrement: onCommit(max(progress - Self.voiceOverStep, 0))
            @unknown default: break
            }
        }
    }

    private func bubble(_ position: Double) -> some View {
        let title = chapterTitle(position)
        return HStack(spacing: 6) {
            Text(position, format: .percent.precision(.fractionLength(0)))
            if !title.isEmpty { Text(title).foregroundStyle(Color.studioInkSoft) }
        }
        .font(.chip)
        .foregroundStyle(Color.studioInk)
        .lineLimit(1)
        .padding(.horizontal, 12)
        .frame(minHeight: 32)
        .frame(maxWidth: Self.bubbleHalfWidth * 2)
        .studioOutlined(Capsule(), fill: .studioCream, lineWidth: 1)
    }

    private func spokenValue(_ position: Double) -> String {
        let title = chapterTitle(position)
        return "\(Int(position * 100)) percent" + (title.isEmpty ? "" : ", \(title)")
    }
}

#if DEBUG
    #Preview("Scrubber") {
        ReaderScrubber(progress: 0.45, chapterStarts: [0.12, 0.27, 0.38, 0.61, 0.8], chapterTitle: { _ in "Chapter four" }, onCommit: { _ in })
            .padding(40)
            .background(Color.studioCream)
    }

    #Preview("Dark, largest text") {
        ReaderScrubber(progress: 0.45, chapterStarts: [0.12, 0.27, 0.38, 0.61, 0.8], chapterTitle: { _ in "Chapter four" }, onCommit: { _ in })
            .padding(40)
            .background(Color.studioCream)
            .preferredColorScheme(.dark)
            .dynamicTypeSize(.accessibility3)
    }
#endif
