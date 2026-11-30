import SwiftUI

/// A rating shown as stars with its words beside them, for reading, not for changing.
struct RatingStars: View {
    let rating: Double

    var body: some View {
        HStack(spacing: 2) {
            ForEach(1...5, id: \.self) { star in
                Image(systemName: StarRating.symbol(star: star, rating: rating))
                    .foregroundStyle(Color.studioGold)
            }
            Text(StarRating.description(for: rating)).font(.chip).foregroundStyle(Color.studioInk).padding(.leading, 6)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(StarRating.description(for: rating))
    }
}

#if DEBUG
    #Preview("Rating") {
        VStack(alignment: .leading, spacing: 8) {
            RatingStars(rating: 3.5)
            RatingStars(rating: 0)
        }
        .padding()
        .background(Color.studioPaper)
    }

    #Preview("Dark, largest text") {
        RatingStars(rating: 3)
            .padding()
            .background(Color.studioPaper)
            .preferredColorScheme(.dark)
            .dynamicTypeSize(.accessibility3)
    }
#endif
