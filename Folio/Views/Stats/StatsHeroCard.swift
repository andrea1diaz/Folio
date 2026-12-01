import SwiftUI

/// The period in one line, with a ring toward the yearly goal and the pace when one is set.
struct StatsHeroCard: View {
    let booksFinished: Int
    let periodName: String
    /// 0 when there is no goal or the period isn't this year.
    var goal = 0
    /// Ahead, on pace or what a month it needs, while the goal isn't reached.
    var pace: String?

    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let layout =
            typeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 16)) : AnyLayout(HStackLayout(alignment: .center, spacing: 16))
        layout {
            VStack(alignment: .leading, spacing: 6) {
                Group {
                    if booksFinished == 0 {
                        Text("No books finished yet")
                    } else {
                        Text("^[\(booksFinished) book](inflect: true) finished")
                    }
                }
                .font(.studioHeading)
                .foregroundStyle(Color.studioInk)
                if goal > 0 {
                    let isReached = ReadingGoal.isReached(books: booksFinished, goal: goal)
                    Label(
                        isReached
                            ? ReadingGoal.reachedText(goal: goal, periodName: periodName)
                            : booksFinished == 0 ? "Goal of \(goal) \(periodName)" : "of \(goal) \(periodName)",
                        systemImage: isReached ? "checkmark.seal" : "target"
                    )
                    .font(.studioByline)
                    .foregroundStyle(Color.studioInkSoft)
                } else if booksFinished > 0 {
                    Text(periodName).font(.studioByline).foregroundStyle(Color.studioInkSoft)
                }
                if let pace { StudioLabel(pace, marked: true) }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            if goal > 0 { ring }
        }
        .studioCard(padding: 24)
        .accessibilityElement(children: .combine)
    }

    /// A sage arc on a cream track between two ink lines, always beside the words it shows.
    private var ring: some View {
        ZStack {
            Circle().stroke(Color.studioCream, lineWidth: 10)
            Circle()
                .trim(from: 0, to: min(Double(booksFinished) / Double(goal), 1))
                .stroke(Color.studioSage, lineWidth: 10)
                .rotationEffect(.degrees(-90))
            Circle().stroke(Color.studioInk, lineWidth: StudioStroke.fine).padding(-5)
            Circle().stroke(Color.studioInk, lineWidth: StudioStroke.fine).padding(5)
        }
        .frame(width: 50, height: 50)
        .padding(5)
        .accessibilityHidden(true)
    }
}

#if DEBUG
    #Preview("Hero") {
        VStack(spacing: 12) {
            StatsHeroCard(booksFinished: 12, periodName: "in 2026")
            StatsHeroCard(booksFinished: 0, periodName: "all time")
            StatsHeroCard(booksFinished: 8, periodName: "in 2026", goal: 20, pace: "2 books a month to reach 20")
        }
        .padding()
        .background(Color.studioCream)
    }

    #Preview("Dark, largest text") {
        StatsHeroCard(booksFinished: 12, periodName: "in 2026", goal: 20, pace: "3 books ahead of pace")
            .padding()
            .background(Color.studioCream)
            .preferredColorScheme(.dark)
            .dynamicTypeSize(.accessibility3)
    }
#endif
