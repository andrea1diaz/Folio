import SwiftUI

/// The year in one line, on the app's one gradient, with a ring toward the yearly goal when one is set.
struct StatsHeroCard: View {
    let booksFinished: Int
    let periodName: String
    /// 0 when there is no goal or the period isn't this year.
    var goal = 0

    var body: some View {
        HStack(spacing: 16) {
            VStack(alignment: .leading, spacing: 4) {
                Text("^[\(booksFinished) book](inflect: true) finished").font(.tabTitle).foregroundStyle(Color.ink)
                if goal > 0 {
                    let isReached = ReadingGoal.isReached(books: booksFinished, goal: goal)
                    Label(
                        isReached ? ReadingGoal.reachedText(goal: goal, periodName: periodName) : "of \(goal) \(periodName)",
                        systemImage: isReached ? "checkmark.seal" : "target"
                    )
                    .font(.rowTitle).foregroundStyle(Color.ink)
                } else {
                    Text(periodName).font(.rowTitle).foregroundStyle(Color.ink)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            if goal > 0 {
                ZStack {
                    Circle().stroke(Color.fieldCream, lineWidth: 8)
                    Circle()
                        .trim(from: 0, to: min(Double(booksFinished) / Double(goal), 1))
                        .stroke(Color.accentCoral, style: StrokeStyle(lineWidth: 8, lineCap: .round))
                        .rotationEffect(.degrees(-90))
                }
                .frame(width: 56, height: 56)
                .accessibilityHidden(true)
            }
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
            StatsHeroCard(booksFinished: 8, periodName: "in 2026", goal: 20)
        }
        .padding()
        .background(Color.pageCream)
    }

    #Preview("Dark, largest text") {
        StatsHeroCard(booksFinished: 12, periodName: "in 2026", goal: 20)
            .padding()
            .background(Color.pageCream)
            .preferredColorScheme(.dark)
            .dynamicTypeSize(.accessibility3)
    }
#endif
