import SwiftUI

/// Rate a book and write a private review. Both are optional.
struct ReviewSheet: View {
    let heading: String
    let bookTitle: String
    let onSave: (_ rating: Double, _ review: String) -> Void
    let onSkip: () -> Void

    @State private var rating: Double
    @State private var review: String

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
                Text(bookTitle).font(.rowTitle).foregroundStyle(Color.ink).multilineTextAlignment(.center)
                StarRating(rating: $rating)
                Text(StarRating.description(for: rating)).font(.chip).foregroundStyle(Color.inkSoft)
            }
            .padding(16)
            .frame(maxWidth: .infinity)
            .background(Color.cardCream, in: RoundedRectangle(cornerRadius: CornerRadius.row))
            TextEditor(text: $review)
                .scrollContentBackground(.hidden)
                .foregroundStyle(Color.ink)
                .padding(12)
                .frame(minHeight: 140)
                .background(Color.fieldCream, in: RoundedRectangle(cornerRadius: CornerRadius.row))
                .overlay(alignment: .topLeading) {
                    if review.isEmpty {
                        Text("Add a private review")
                            .foregroundStyle(Color.inkSoft)
                            .padding(.horizontal, 17)
                            .padding(.vertical, 20)
                            .allowsHitTesting(false)
                            .accessibilityHidden(true)
                    }
                }
                .accessibilityLabel("Review")
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 12) { buttons }
                VStack(spacing: 12) { buttons }
            }
        }
        .padding(24)
        .readerSheetStyle()
        .presentationDetents([.medium, .large])
    }

    @ViewBuilder private var buttons: some View {
        Button("Not now", action: onSkip)
            .font(.capsuleButton)
            .foregroundStyle(Color.ink)
            .frame(maxWidth: .infinity, minHeight: 48)
            .background(Color.cardCream, in: Capsule())
        Button {
            onSave(rating, review)
        } label: {
            Text("Save")
                .font(.capsuleButton)
                .foregroundStyle(Color.onAccent)
                .frame(maxWidth: .infinity, minHeight: 48)
                .background(Color.accentCoral, in: Capsule())
        }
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
