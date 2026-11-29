import SwiftUI

/// The top of the library: the title with a count, stats and settings, then search, the sort and filter menu and import.
struct LibraryHeader: View {
    let title: String
    let subtitle: String
    @Binding var searchText: String
    var isSearchFocused: FocusState<Bool>.Binding
    @Binding var sort: LibrarySort
    @Binding var filter: LibraryFilter
    let facts: LibraryFacts
    let isImporting: Bool
    let importBooks: () -> Void
    let showStats: () -> Void
    let showSettings: () -> Void
    let select: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(alignment: .top, spacing: 12) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(title).font(.tabTitle).foregroundStyle(Color.ink).accessibilityAddTraits(.isHeader)
                    if !subtitle.isEmpty { Text(subtitle).font(.subheadline).foregroundStyle(Color.inkSoft) }
                }
                Spacer()
                ReaderCircleButton(systemImage: "chart.bar", label: "Reading stats", action: showStats)
                ReaderCircleButton(systemImage: "gearshape", label: "Settings", action: showSettings)
            }
            HStack(spacing: 12) {
                LibrarySearchField(settledText: $searchText, isFocused: isSearchFocused)
                LibraryOptionsMenu(sort: $sort, filter: $filter, facts: facts, select: select)
                Button(action: importBooks) {
                    Group {
                        if isImporting {
                            ProgressView().tint(Color.onAccent)
                        } else {
                            Image(systemName: "plus").font(.title3.weight(.semibold))
                        }
                    }
                    .foregroundStyle(Color.onAccent)
                    .frame(width: 48, height: 48)
                    .background(Color.accentCoral, in: Circle())
                }
                .disabled(isImporting)
                .accessibilityLabel(isImporting ? "Importing" : "Import books")
            }
        }
    }
}

#if DEBUG
    private struct HeaderPreview: View {
        @FocusState private var isFocused: Bool

        var body: some View {
            LibraryHeader(
                title: "Library", subtitle: "6 books, 2 reading", searchText: .constant(""), isSearchFocused: $isFocused,
                sort: .constant(.recommended), filter: .constant(LibraryFilter()), facts: .preview, isImporting: false, importBooks: {},
                showStats: {}, showSettings: {}, select: {}
            )
            .padding()
            .background(Color.pageCream)
        }
    }

    #Preview("Header") {
        HeaderPreview()
    }

    #Preview("Dark, largest text") {
        HeaderPreview()
            .preferredColorScheme(.dark)
            .dynamicTypeSize(.accessibility3)
    }
#endif
