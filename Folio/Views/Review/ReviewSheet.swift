import SwiftUI

/// Rate a book and write a private review. Both are optional.
struct ReviewSheet: View {
    let heading: String
    let bookTitle: String
    let onSave: (_ rating: Double, _ review: String) -> Void
    let onSkip: () -> Void

    @State private var rating: Double
    @State private var review: String
    @FocusState private var isReviewFocused: Bool

    init(
        heading: String, bookTitle: String, rating: Double, review: String, onSave: @escaping (Double, String) -> Void,
        onSkip: @escaping () -> Void
    ) {
        self.heading = heading
        self.bookTitle = bookTitle
        self.onSave = onSave
        self.onSkip = onSkip
        _rating = State(initialValue: rating)
        _review = State(initialValue: review)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            SheetHeader(title: heading, onClose: onSkip)
            VStack(spacing: 4) {
                Text(bookTitle).font(.studioRowTitle).foregroundStyle(Color.studioInk).multilineTextAlignment(.center)
                StarRating(rating: $rating)
                Text(StarRating.description(for: rating)).font(.chip).foregroundStyle(Color.studioInkSoft)
            }
            .frame(maxWidth: .infinity)
            .studioCard()
            StudioTextEditor(placeholder: "Add a private review", text: $review, isFocused: $isReviewFocused)
                .accessibilityLabel("Review")
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 12) { buttons }
                VStack(spacing: 12) { buttons }
            }
        }
        .padding(24)
        .studioSheetStyle()
        .presentationDetents([.medium, .large])
    }

    @ViewBuilder private var buttons: some View {
        Button(action: onSkip) {
            Text("Not now").frame(maxWidth: .infinity).studioPillLabel()
        }
        .buttonStyle(.plain)
        Button {
            onSave(rating, review)
        } label: {
            Text("Save").frame(maxWidth: .infinity).studioPillLabel(filled: true)
        }
        .buttonStyle(.plain)
    }
}

#if DEBUG
    #Preview("Review") {
        Color.clear.sheet(isPresented: .constant(true)) {
            ReviewSheet(heading: "You finished it", bookTitle: "Fourth Wing", rating: 0, review: "", onSave: { _, _ in }, onSkip: {})
        }
    }

    #Preview("Dark, largest text") {
        Color.clear.sheet(isPresented: .constant(true)) {
            ReviewSheet(
                heading: "Your review", bookTitle: "Fourth Wing", rating: 3.5, review: "Fast and fun, the ending dragged a little.",
                onSave: { _, _ in }, onSkip: {})
        }
        .preferredColorScheme(.dark)
        .dynamicTypeSize(.accessibility3)
    }
#endif
