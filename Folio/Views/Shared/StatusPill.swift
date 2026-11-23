import SwiftUI

/// Where a book stands, always an icon plus words.
struct StatusPill: View {
    let status: ReadingStatus

    var body: some View {
        Label {
            Text(status.label).foregroundStyle(Color.ink)
        } icon: {
            Image(systemName: status.symbol).foregroundStyle(status.color)
        }
        .font(.chip)
        .padding(.horizontal, 10)
        .padding(.vertical, 5)
        .background(Color.fieldCream, in: Capsule())
    }
}

#if DEBUG
    #Preview("Statuses") {
        VStack(spacing: 12) {
            ForEach(ReadingStatus.allCases, id: \.self) { StatusPill(status: $0) }
        }
        .padding()
        .background(Color.cardCream)
    }

    #Preview("Dark, largest text") {
        VStack(spacing: 12) {
            ForEach(ReadingStatus.allCases, id: \.self) { StatusPill(status: $0) }
        }
        .padding()
        .background(Color.cardCream)
        .preferredColorScheme(.dark)
        .dynamicTypeSize(.accessibility3)
    }
#endif
