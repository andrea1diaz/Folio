import SwiftUI

/// Where a book stands, under its title: how far in while reading, "Finished" and the rating when done.
/// `showsLabel` is off inside a section that is one status, where the label would repeat the heading.
struct BookStatusLine: View {
    let status: ReadingStatus
    let progress: Double
    let stars: Double?
    let showsLabel: Bool

    var body: some View {
        switch status {
        case .reading:
            VStack(alignment: .leading, spacing: 4) {
                ProgressView(value: progress).tint(Color.studioGold)
                Label {
                    Text(showsLabel ? "Reading \(percent)" : percent)
                } icon: {
                    if showsLabel { Image(systemName: status.symbol).foregroundStyle(status.color) }
                }
                .labelStyle(.titleAndIcon)
                .font(.chip)
                .foregroundStyle(Color.studioInkSoft)
            }
        case .finished:
            FlowLayout(spacing: 8) {
                if showsLabel { label }
                if let stars {
                    Label(stars.formatted(.number.precision(.fractionLength(0...1))), systemImage: "star.fill")
                        .font(.chip).foregroundStyle(Color.studioInkSoft)
                }
            }
        case .unread:
            if showsLabel { label }
        }
    }

    private var percent: String { "\(Int((progress * 100).rounded()))%" }

    private var label: some View {
        Label {
            Text(status.label)
        } icon: {
            Image(systemName: status.symbol).foregroundStyle(status.color)
        }
        .font(.chip)
        .foregroundStyle(Color.studioInkSoft)
    }

    /// What VoiceOver adds to the card's sentence.
    static func spokenText(status: ReadingStatus, progress: Double, stars: Double?) -> String {
        switch status {
        case .reading: "Reading, \(Int((progress * 100).rounded())) percent"
        case .finished:
            stars.map { "Finished, rated \($0.formatted(.number.precision(.fractionLength(0...1)))) stars" } ?? "Finished"
        case .unread: "Unread"
        }
    }
}

#if DEBUG
    #Preview("Statuses") {
        VStack(alignment: .leading, spacing: 16) {
            BookStatusLine(status: .reading, progress: 0.42, stars: nil, showsLabel: true)
            BookStatusLine(status: .reading, progress: 0.42, stars: nil, showsLabel: false)
            BookStatusLine(status: .finished, progress: 1, stars: 4.5, showsLabel: true)
            BookStatusLine(status: .finished, progress: 1, stars: nil, showsLabel: true)
            BookStatusLine(status: .unread, progress: 0, stars: nil, showsLabel: true)
        }
        .frame(width: 170)
        .padding()
        .background(Color.studioCream)
    }

    #Preview("Dark, largest text") {
        VStack(alignment: .leading, spacing: 16) {
            BookStatusLine(status: .reading, progress: 0.42, stars: nil, showsLabel: true)
            BookStatusLine(status: .finished, progress: 1, stars: 4.5, showsLabel: true)
        }
        .frame(width: 170)
        .padding()
        .background(Color.studioCream)
        .preferredColorScheme(.dark)
        .dynamicTypeSize(.accessibility3)
    }
#endif
