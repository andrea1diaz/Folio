import SwiftUI

/// The filter choices that are on, as chips under the header that each take one off, and a way to clear them all.
struct LibraryActiveFilters: View {
    @Binding var filter: LibraryFilter

    var body: some View {
        FlowLayout {
            ForEach(filter.tags.sorted(), id: \.self) { chip($0.capitalized, in: \.tags, value: $0) }
            ForEach(filter.moods.sorted(), id: \.self) { chip($0.sentenceCased, in: \.moods, value: $0) }
            ForEach(filter.hiddenWarnings.sorted(), id: \.self) { chip("Hiding \($0)", in: \.hiddenWarnings, value: $0) }
            ForEach(filter.hiddenSpice.sorted(), id: \.self) { chip("Hiding \($0)", in: \.hiddenSpice, value: $0) }
            Button("Clear all") { filter = LibraryFilter() }
                .font(.chip)
                .foregroundStyle(Color.studioInk)
                .padding(.horizontal, 12)
                .frame(minHeight: 44)
                .contentShape(Rectangle())
                .accessibilityLabel("Clear all filters")
        }
        .accessibilityElement(children: .contain)
        .accessibilityLabel("Filters on")
    }

    private func chip(_ text: String, in keyPath: WritableKeyPath<LibraryFilter, Set<String>>, value: String) -> some View {
        Button {
            filter[keyPath: keyPath].remove(value)
        } label: {
            HStack(spacing: 6) {
                Text(text)
                Image(systemName: "xmark").font(.caption.weight(.semibold)).accessibilityHidden(true)
            }
            .font(.chip)
            .foregroundStyle(Color.studioInk)
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(Color.studioPaper, in: Capsule())
            .overlay(Capsule().strokeBorder(Color.studioInk, lineWidth: 1))
            .frame(minHeight: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Remove filter: \(text)")
    }
}

#if DEBUG
    private struct ActiveFiltersPreview: View {
        @State private var filter = LibraryFilter(tags: ["fantasy"], moods: ["dark"], hiddenWarnings: ["death"], hiddenSpice: ["spicy"])

        var body: some View {
            LibraryActiveFilters(filter: $filter).padding().background(Color.studioCream)
        }
    }

    #Preview("Active filters") {
        ActiveFiltersPreview()
    }

    #Preview("Dark, largest text") {
        ActiveFiltersPreview()
            .preferredColorScheme(.dark)
            .dynamicTypeSize(.accessibility3)
    }
#endif
