import SwiftUI

/// The year in one line, on the app's one gradient.
struct StatsHeroCard: View {
    let booksFinished: Int
    let periodName: String

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("^[\(booksFinished) book](inflect: true) finished").font(.tabTitle).foregroundStyle(Color.ink)
            Text(periodName).font(.rowTitle).foregroundStyle(Color.ink)
        }
        .padding(24)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            LinearGradient(colors: [.heroStart, .heroEnd], startPoint: .topLeading, endPoint: .bottomTrailing),
            in: RoundedRectangle(cornerRadius: CornerRadius.card)
        )
        .accessibilityElement(children: .combine)
    }
}

#if DEBUG
    #Preview("Hero") {
        VStack(spacing: 12) {
            StatsHeroCard(booksFinished: 12, periodName: "in 2026")
            StatsHeroCard(booksFinished: 1, periodName: "all time")
        }
        .padding()
        .background(Color.pageCream)
    }

    #Preview("Dark, largest text") {
        StatsHeroCard(booksFinished: 12, periodName: "in 2026")
            .padding()
            .background(Color.pageCream)
            .preferredColorScheme(.dark)
            .dynamicTypeSize(.accessibility3)
    }
#endif
