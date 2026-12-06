import SwiftUI

/// The period's stats drawn to share as an image: the books finished and the time tiles, never a book's title.
struct StatsRecapCard: View {
    let recap: StatsRecap

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            VStack(alignment: .leading, spacing: 6) {
                Text(recap.title).font(.studioTitle).foregroundStyle(Color.studioInk)
                StudioLabel("Folio")
            }
            .padding(24)
            .frame(maxWidth: .infinity, alignment: .leading)
            .studioBand()
            VStack(spacing: 12) {
                StatsHeroCard(booksFinished: recap.booksFinished, periodName: recap.periodName, goal: recap.goal)
                Grid(horizontalSpacing: 12, verticalSpacing: 12) {
                    GridRow { StatTile.each(Array(recap.tiles.prefix(2))) }
                    GridRow { StatTile.each(Array(recap.tiles.dropFirst(2).prefix(2))) }
                }
            }
            .padding([.horizontal, .bottom], 24)
        }
        .frame(width: StatsRecap.width)
        .background(Color.studioCream)
    }
}

#if DEBUG
    #Preview("Recap") {
        ScrollView { StatsRecapCard(recap: PreviewData.statsRecap) }
    }

    #Preview("Dark, largest text") {
        ScrollView { StatsRecapCard(recap: PreviewData.statsRecap) }
            .preferredColorScheme(.dark)
            .dynamicTypeSize(.accessibility3)
    }
#endif
