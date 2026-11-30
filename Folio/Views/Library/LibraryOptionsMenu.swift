import SwiftUI

/// The round menu next to search: how the library is sorted, which tags, moods, warnings and spice narrow it, and selecting books.
struct LibraryOptionsMenu: View {
    @Binding var sort: LibrarySort
    @Binding var filter: LibraryFilter
    let facts: LibraryFacts
    let select: () -> Void

    var body: some View {
        let isOn = sort != .recommended || filter.isActive
        Menu {
            Picker("Sort by", selection: $sort) {
                ForEach(LibrarySort.allCases) { Label($0.title, systemImage: $0.symbol).tag($0) }
            }
            options("Tags", systemImage: "tag", values: facts.tagOptions, in: \.tags, label: \.capitalized, hides: false)
            options(
                "Moods", systemImage: "theatermasks", values: facts.moodOptions, in: \.moods, label: \.sentenceCased, hides: false,
                emptyText: "Moods come from Hardcover. Refresh a book's details to load them")
            options(
                "Hide warnings", systemImage: "exclamationmark.triangle", values: facts.warningOptions, in: \.hiddenWarnings,
                label: \.capitalized, hides: true)
            options(
                "Hide spice", systemImage: "flame", values: facts.spiceOptions, in: \.hiddenSpice, label: \.sentenceCased, hides: true,
                emptyText: "Spice comes from Fable. Open or refresh a book's details to load it")
            if isOn {
                Button("Reset", systemImage: "arrow.counterclockwise") {
                    sort = .recommended
                    filter = LibraryFilter()
                }
            }
            Divider()
            Button("Select books", systemImage: "checkmark.circle", action: select)
        } label: {
            Image(systemName: "slider.horizontal.3")
                .font(.title3.weight(.semibold))
                .foregroundStyle(Color.ink)
                .frame(width: 48, height: 48)
                .background(Color.cardCream, in: Circle())
                .overlay(alignment: .topTrailing) {
                    if isOn {
                        Circle().fill(Color.accentCoral).frame(width: 12, height: 12).padding(6).accessibilityHidden(true)
                    }
                }
        }
        .accessibilityLabel("Sort and filter")
        .accessibilityValue(filter.spokenValue(sort: sort))
    }

    /// A submenu of choices that keeps, or with `hides` drops, the books with any of them.
    private func options(
        _ title: String, systemImage: String, values: [String], in keyPath: WritableKeyPath<LibraryFilter, Set<String>>,
        label: KeyPath<String, String>, hides: Bool, emptyText: String = "Open or refresh a book's details to load its data"
    ) -> some View {
        Menu(title, systemImage: systemImage) {
            if values.isEmpty {
                Text(emptyText)
            } else {
                Section(hides ? "Hides books with any of these" : "Shows books with any of these") {
                    ForEach(values, id: \.self) { value in
                        Toggle(value[keyPath: label], isOn: toggle(value, in: keyPath))
                    }
                }
            }
        }
    }

    private func toggle(_ value: String, in keyPath: WritableKeyPath<LibraryFilter, Set<String>>) -> Binding<Bool> {
        Binding(
            get: { filter[keyPath: keyPath].contains(value) },
            set: { isOn in
                if isOn {
                    filter[keyPath: keyPath].insert(value)
                } else {
                    filter[keyPath: keyPath].remove(value)
                }
            })
    }
}

#if DEBUG
    private struct OptionsMenuPreview: View {
        @State private var sort = LibrarySort.recommended
        @State private var filter = LibraryFilter()

        var body: some View {
            HStack(spacing: 24) {
                LibraryOptionsMenu(sort: $sort, filter: $filter, facts: .preview, select: {})
                LibraryOptionsMenu(sort: .constant(.title), filter: .constant(LibraryFilter(tags: ["fantasy"])), facts: .preview, select: {})
            }
            .padding()
            .background(Color.pageCream)
        }
    }

    #Preview("Options") {
        OptionsMenuPreview()
    }

    #Preview("Dark, largest text") {
        OptionsMenuPreview()
            .preferredColorScheme(.dark)
            .dynamicTypeSize(.accessibility3)
    }
#endif
