import SwiftUI

/// The round menu next to search: how the library is sorted, which tags and warnings narrow it, and selecting books.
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
            Menu("Tags", systemImage: "tag") {
                if facts.tagOptions.isEmpty { Text("Open a book's details to load its data") }
                ForEach(facts.tagOptions, id: \.self) { tag in
                    Toggle(tag.capitalized, isOn: toggle(tag, in: \.tags))
                }
            }
            Menu("Hide warnings", systemImage: "exclamationmark.triangle") {
                if facts.warningOptions.isEmpty { Text("Open a book's details to load its data") }
                ForEach(facts.warningOptions, id: \.self) { warning in
                    Toggle(warning.capitalized, isOn: toggle(warning, in: \.hiddenWarnings))
                }
            }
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
        .accessibilityValue(isOn ? "On" : "")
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
