import SwiftUI

/// Five stars to rate a book in half steps: tap, or slide a finger across them as in Letterboxd. The left half of a star
/// gives a half, the right half a full star. Tapping the chosen value again clears the rating, and sliding off the left
/// edge clears it too. For VoiceOver it is one adjustable element.
struct StarRating: View {
    @Binding var rating: Double

    private let starSize: CGFloat = 44
    @State private var ratingBeforeTouch: Double?

    var body: some View {
        HStack(spacing: 0) {
            ForEach(1...5, id: \.self) { star in
                Image(systemName: Self.symbol(star: star, rating: rating))
                    .font(.title2)
                    .foregroundStyle(Color.studioGold)
                    .frame(width: starSize, height: starSize)
            }
        }
        .contentShape(Rectangle())
        .gesture(
            DragGesture(minimumDistance: 0)
                .onChanged { drag in
                    if ratingBeforeTouch == nil { ratingBeforeTouch = rating }
                    rating = value(at: drag.location.x)
                }
                .onEnded { drag in
                    let isTap = abs(drag.translation.width) < 4
                    if isTap, ratingBeforeTouch == rating { rating = 0 }
                    ratingBeforeTouch = nil
                }
        )
        .sensoryFeedback(.selection, trigger: rating)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Rating")
        .accessibilityValue(Self.description(for: rating))
        .accessibilityAdjustableAction { direction in
            switch direction {
            case .increment: rating = min(rating + 0.5, 5)
            case .decrement: rating = max(rating - 0.5, 0)
            @unknown default: break
            }
        }
    }

    private func value(at x: CGFloat) -> Double {
        guard x > 0 else { return 0 }
        return min((x / starSize * 2).rounded(.up) / 2, 5)
    }

    /// Full, half or empty star for the position `star` (1 to 5) of a rating.
    static func symbol(star: Int, rating: Double) -> String {
        if rating >= Double(star) { return "star.fill" }
        if rating >= Double(star) - 0.5 { return "star.leadinghalf.filled" }
        return "star"
    }

    /// How a rating is read out and written, never by the stars alone.
    static func description(for rating: Double) -> String {
        guard rating > 0 else { return "Not rated" }
        let whole = Int(rating)
        return "\(rating == Double(whole) ? "\(whole)" : "\(whole).5") of 5 stars"
    }
}

#if DEBUG
    #Preview("Stars") {
        VStack(spacing: 12) {
            StarRating(rating: .constant(0))
            StarRating(rating: .constant(3.5))
            StarRating(rating: .constant(5))
        }
        .padding()
        .background(Color.studioPaper)
    }

    #Preview("Dark, largest text") {
        StarRating(rating: .constant(4.5))
            .padding()
            .background(Color.studioPaper)
            .preferredColorScheme(.dark)
            .dynamicTypeSize(.accessibility3)
    }
#endif
