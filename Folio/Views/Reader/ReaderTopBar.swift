import SwiftUI

/// Close, the book and chapter being read, and how far along it is with the time left.
struct ReaderTopBar: View {
    let title: String
    let chapter: String
    let progress: Double
    /// Seconds left at the book's pace, once there is enough reading to know it.
    let timeLeft: Int?
    let close: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            StudioCircleButton(systemImage: "chevron.down", label: "Close book", action: close)
                .hoverEffect()
                .help("Close book")
            VStack(spacing: 2) {
                Text(title).font(.studioRowTitle).foregroundStyle(Color.studioInk)
                if !chapter.isEmpty {
                    Text(chapter).font(.studioRowByline).foregroundStyle(Color.studioInkSoft)
                }
            }
            .lineLimit(1)
            .frame(maxWidth: .infinity)
            .accessibilityElement(children: .combine)
            HStack(spacing: 8) {
                Text(progress, format: .percent.precision(.fractionLength(0))).foregroundStyle(Color.studioInk)
                if let timeLeft { Text("\(ReadingDurationText.short(timeLeft)) left").foregroundStyle(Color.studioInkSoft) }
            }
            .font(.chip)
            .lineLimit(1)
            .padding(.horizontal, 14)
            .frame(minHeight: 44)
            .studioOutlined(Capsule(), fill: .studioCream, lineWidth: 1)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(
                "\(Int(progress * 100)) percent read" + (timeLeft.map { ", about \(ReadingDurationText.spoken($0)) left" } ?? ""))
        }
        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
    }
}

#if DEBUG
    #Preview("Top bar") {
        ReaderTopBar(title: "The Night Circus", chapter: "Le Cirque des Rêves", progress: 0.45, timeLeft: 7800, close: {})
            .padding()
            .background(Color.studioCream)
    }

    #Preview("Dark, largest text") {
        ReaderTopBar(title: "The Night Circus", chapter: "Le Cirque des Rêves", progress: 0.45, timeLeft: nil, close: {})
            .padding()
            .background(Color.studioCream)
            .preferredColorScheme(.dark)
            .dynamicTypeSize(.accessibility3)
    }
#endif
