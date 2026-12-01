import SwiftUI

/// Outlined bars in the chart's own color on an ink baseline, each value written over its bar and the labels under, the
/// studio look of the stats charts. Values hide at accessibility sizes, where the line above the chart names the busiest bar.
struct StudioBarChart: View {
    struct Bar: Identifiable {
        let id: Int
        /// Under the bar, nil to leave it unlabelled.
        let label: String?
        let value: Double
        /// Over the bar, nil for an empty one.
        let valueText: String?
        let spokenName: String
        let spokenValue: String
    }

    let bars: [Bar]
    /// Each chart takes its own studio color so the screen doesn't repeat one.
    let fill: Color

    @ScaledMetric(relativeTo: .caption) private var height: CGFloat = 150
    @ScaledMetric(relativeTo: .caption) private var valueRoom: CGFloat = 18
    @Environment(\.dynamicTypeSize) private var typeSize

    private static let spacing: CGFloat = 6
    private static let radius: CGFloat = 6

    var body: some View {
        let top = bars.map(\.value).max() ?? 0
        let showsValues = !typeSize.isAccessibilitySize
        let barRoom = height - (showsValues ? valueRoom : 0)
        VStack(spacing: 6) {
            HStack(alignment: .bottom, spacing: Self.spacing) {
                ForEach(bars) { bar in
                    VStack(spacing: 4) {
                        if showsValues, let valueText = bar.valueText {
                            Text(valueText).font(.studioLabel).foregroundStyle(Color.studioInk).lineLimit(1).minimumScaleFactor(0.6)
                        }
                        if bar.value > 0, top > 0 {
                            barShape.frame(height: max(barRoom * bar.value / top, 4))
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel(bar.spokenName)
                    .accessibilityValue(bar.spokenValue)
                }
            }
            .frame(height: height, alignment: .bottom)
            .overlay(alignment: .bottom) { Rectangle().fill(Color.studioInk).frame(height: StudioStroke.width) }
            HStack(spacing: Self.spacing) {
                ForEach(bars) { bar in
                    Text(bar.label ?? "")
                        .font(.studioLabel)
                        .foregroundStyle(Color.studioInkSoft)
                        .lineLimit(1)
                        .minimumScaleFactor(0.5)
                        .frame(maxWidth: .infinity)
                }
            }
            .accessibilityHidden(true)
        }
        .accessibilityElement(children: .contain)
    }

    private var barShape: some View {
        let shape = UnevenRoundedRectangle(topLeadingRadius: Self.radius, topTrailingRadius: Self.radius)
        return shape.fill(fill).overlay(shape.stroke(Color.studioInk, lineWidth: StudioStroke.width))
    }
}

#if DEBUG
    #Preview("Bars") {
        StudioBarChart(bars: PreviewData.studioBars, fill: .studioSky)
            .studioCard(padding: 20)
            .padding()
            .background(Color.studioCream)
    }

    #Preview("Dark, largest text") {
        StudioBarChart(bars: PreviewData.studioBars, fill: .studioSky)
            .studioCard(padding: 20)
            .padding()
            .background(Color.studioCream)
            .preferredColorScheme(.dark)
            .dynamicTypeSize(.accessibility3)
    }
#endif
