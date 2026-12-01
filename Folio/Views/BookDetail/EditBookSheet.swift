import SwiftData
import SwiftUI

/// Edit a book's title, authors, ISBN, Kindle ASIN and language. Closing with changes asks before throwing them away, and `onSaved`
/// says whether the book data was dropped so the details screen can look the book up again.
struct EditBookSheet: View {
    let book: Book
    let onSaved: (_ needsNewBookData: Bool) -> Void

    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @State private var draft: BookDetailsDraft
    @State private var original: BookDetailsDraft
    @State private var languages: [LanguageChoice] = []
    @State private var triedToSave = false
    @State private var confirmsDiscard = false
    @FocusState private var focus: Field?

    private enum Field {
        case title, authors, isbn, asin
    }

    init(book: Book, onSaved: @escaping (_ needsNewBookData: Bool) -> Void) {
        self.book = book
        self.onSaved = onSaved
        let draft = BookDetailsDraft(book)
        _draft = State(initialValue: draft)
        _original = State(initialValue: draft)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                SheetHeader(title: "Edit details", onClose: close)
                field("Title", text: $draft.title, as: .title, problem: .missingTitle)
                    .textInputAutocapitalization(.words)
                    .submitLabel(.next)
                    .onSubmit { focus = .authors }
                field("Authors", text: $draft.authors, as: .authors, hint: "Separate names with commas")
                    .textInputAutocapitalization(.words)
                    .submitLabel(.next)
                    .onSubmit { focus = .isbn }
                field("ISBN", text: $draft.isbn, as: .isbn, problem: .invalidISBN, hint: "10 or 13 digits, or leave it empty")
                    .keyboardType(.numbersAndPunctuation)
                    .submitLabel(.next)
                    .onSubmit { focus = .asin }
                field(
                    "Kindle ASIN", text: $draft.asin, as: .asin, problem: .invalidASIN,
                    hint: "For books Fable lists only by it. Paste the Amazon or Fable link, or the code"
                )
                .textInputAutocapitalization(.characters)
                .submitLabel(.done)
                language
                if draft.problem == nil, draft.needsNewBookData(for: book) {
                    Text("Saving looks the book up again in Fable and Hardcover.")
                        .font(.footnote)
                        .foregroundStyle(Color.studioInkSoft)
                }
                ViewThatFits(in: .horizontal) {
                    HStack(spacing: 12) { buttons }
                    VStack(spacing: 12) { buttons }
                }
            }
            .padding(24)
        }
        .scrollDismissesKeyboard(.interactively)
        .studioSheetStyle()
        .presentationDetents([.large])
        .interactiveDismissDisabled(draft != original)
        .confirmationDialog("Discard your changes?", isPresented: $confirmsDiscard, titleVisibility: .visible) {
            Button("Discard changes", role: .destructive) { dismiss() }
            Button("Keep editing", role: .cancel) {}
        }
        .onAppear { languages = LanguageChoice.all(keeping: book.language) }
    }

    private func field(
        _ title: String, text: Binding<String>, as field: Field, problem: BookDetailsDraft.Problem? = nil, hint: String? = nil
    ) -> some View {
        let showsProblem = problem != nil && draft.problem == problem && (triedToSave || focus != field)
        return VStack(alignment: .leading, spacing: 6) {
            StudioLabel(title)
            TextField(title, text: text)
                .focused($focus, equals: field)
                .autocorrectionDisabled()
                .foregroundStyle(Color.studioInk)
                .padding(.horizontal, 14)
                .frame(minHeight: 48)
                .studioOutlined(RoundedRectangle(cornerRadius: CornerRadius.row), fill: .studioPaper)
                .overlay {
                    if showsProblem {
                        RoundedRectangle(cornerRadius: CornerRadius.row).strokeBorder(Color.studioRed, lineWidth: StudioStroke.width)
                    }
                }
            if showsProblem, let problem {
                Label(problem.message, systemImage: "exclamationmark.circle")
                    .font(.footnote)
                    .foregroundStyle(Color.studioRed)
            } else if let hint {
                Text(hint).font(.footnote).foregroundStyle(Color.studioInkSoft)
            }
        }
    }

    private var language: some View {
        VStack(alignment: .leading, spacing: 6) {
            StudioLabel("Language")
            Menu {
                Picker("Language", selection: $draft.language) {
                    Text("None").tag("")
                    ForEach(languages) { Text($0.name).tag($0.code) }
                }
            } label: {
                HStack {
                    Text(languages.first { $0.code == draft.language }?.name ?? "None")
                    Spacer()
                    Image(systemName: "chevron.up.chevron.down").font(.footnote.weight(.semibold))
                }
                .foregroundStyle(Color.studioInk)
                .padding(.horizontal, 14)
                .frame(minHeight: 48)
                .studioOutlined(RoundedRectangle(cornerRadius: CornerRadius.row), fill: .studioPaper)
                .contentShape(RoundedRectangle(cornerRadius: CornerRadius.row))
            }
            .accessibilityLabel("Language")
            .accessibilityValue(languages.first { $0.code == draft.language }?.name ?? "None")
        }
    }

    @ViewBuilder private var buttons: some View {
        Button(action: close) {
            Text("Cancel").frame(maxWidth: .infinity).studioPillLabel()
        }
        .buttonStyle(.plain)
        Button(action: save) {
            Text("Save").frame(maxWidth: .infinity).studioPillLabel(filled: true)
        }
        .buttonStyle(.plain)
    }

    private func close() {
        if draft != original { confirmsDiscard = true } else { dismiss() }
    }

    private func save() {
        if let problem = draft.problem {
            triedToSave = true
            AccessibilityNotification.Announcement(problem.message).post()
            return
        }
        let needsNewBookData = BookActions.updateDetails(of: book, to: draft, context: context)
        onSaved(needsNewBookData)
        dismiss()
    }
}

#if DEBUG
    #Preview("Edit details") {
        Color.clear.sheet(isPresented: .constant(true)) {
            EditBookSheet(book: PreviewData.samples[0]) { _ in }
        }
        .previewEnvironment()
    }

    #Preview("Dark, largest text") {
        Color.clear.sheet(isPresented: .constant(true)) {
            EditBookSheet(book: PreviewData.samples[2]) { _ in }
        }
        .previewEnvironment()
        .preferredColorScheme(.dark)
        .dynamicTypeSize(.accessibility3)
    }
#endif
