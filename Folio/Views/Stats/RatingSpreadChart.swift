import SwiftUI

/// How many reads got each rating, in half stars.
struct RatingSpreadChart: View {
    /// Counts for 0.5, 1, 1.5 ... 5 stars.
    let spread: [Int]

    @State private var bars: [StudioBarChart.Bar] = []
    @State private var mostGiven: String?

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            StudioLabel("Ratings", marked: true)
            if let mostGiven {
                Text(mostGiven).font(.studioRowByline).foregroundStyle(Color.studioInkSoft)
            }
            StudioBarChart(bars: bars, fill: .studioRose)
        }
        .studioCard(padding: 20)
        .onAppear(perform: rebuild)
        .onChange(of: spread) { rebuild() }
    }

    private func rebuild() {
        bars = Self.bars(for: spread)
        mostGiven = Self.mostGiven(in: spread)
    }

    /// "Most given: 4 stars, 6 books", the lower rating on a tie, nil when nothing was rated.
    static func mostGiven(in spread: [Int]) -> String? {
        spread.enumerated().map { (step: $0.offset + 1, count: $0.element) }.earliestMax(by: \.count).map { best in
            "Most given: \(stars(step: best.step)), \(books(best.count))"
        }
    }

    /// Whole stars are labelled under their bar, half stars only for VoiceOver.
    static func bars(for spread: [Int]) -> [StudioBarChart.Bar] {
        spread.enumerated().map { index, count in
            let step = index + 1
            return StudioBarChart.Bar(
                id: step, label: step.isMultiple(of: 2) ? label(step: step) : nil, value: Double(count),
                valueText: count == 0 ? nil : "\(count)", spokenName: stars(step: step), spokenValue: books(count))
        }
    }

    /// "0.5", "1", "1.5" ..., written without the locale so it reads the same everywhere.
    static func label(step: Int) -> String {
        step.isMultiple(of: 2) ? "\(step / 2)" : "\(step / 2).5"
    }

    private static func stars(step: Int) -> String {
        step == 2 ? "1 star" : "\(label(step: step)) stars"
    }

    private static func books(_ count: Int) -> String {
        count == 1 ? "1 book" : "\(count) books"
    }
}

#if DEBUG
    #Preview("Ratings chart") {
        RatingSpreadChart(spread: PreviewData.ratingSpread)
            .padding()
            .background(Color.studioCream)
    }

    #Preview("Dark, largest text") {
        RatingSpreadChart(spread: PreviewData.ratingSpread)
            .padding()
            .background(Color.studioCream)
            .preferredColorScheme(.dark)
            .dynamicTypeSize(.accessibility3)
    }
#endif
