import SwiftUI

/// The sage band at the top of the library: a greeting or the section's name with a count, stats and settings, then
/// search, the sort and filter menu, selecting and import.
struct LibraryHeader: View {
    let title: String
    let subtitle: String
    @Binding var searchText: String
    var isSearchFocused: FocusState<Bool>.Binding
    @Binding var sort: LibrarySort
    @Binding var filter: LibraryFilter
    let facts: LibraryFacts
    let isImporting: Bool
    let isSelecting: Bool
    let importBooks: () -> Void
    let showStats: () -> Void
    let showSettings: () -> Void
    let toggleSelecting: () -> Void

    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            HStack(alignment: .top, spacing: 12) {
                VStack(alignment: .leading, spacing: 6) {
                    Text(title).font(.studioTitle).foregroundStyle(Color.studioInk).accessibilityAddTraits(.isHeader)
                    if !subtitle.isEmpty { StudioLabel(subtitle) }
                }
                Spacer()
                StudioCircleButton(systemImage: "chart.bar", label: "Reading stats", action: showStats)
                StudioCircleButton(systemImage: "gearshape", label: "Settings", action: showSettings)
            }
            let layout =
                typeSize.isAccessibilitySize
                ? AnyLayout(VStackLayout(alignment: .leading, spacing: 12)) : AnyLayout(HStackLayout(spacing: 12))
            layout {
                LibrarySearchField(settledText: $searchText, isFocused: isSearchFocused)
                HStack(spacing: 12) {
                    LibraryOptionsMenu(sort: $sort, filter: $filter, facts: facts)
                    Button(isSelecting ? "Done" : "Select", action: toggleSelecting)
                        .buttonStyle(.plain)
                        .studioPillLabel(filled: isSelecting)
                        .accessibilityLabel(isSelecting ? "Done selecting" : "Select books")
                    importButton
                }
            }
        }
        .padding(.horizontal, 24)
        .padding(.top, 16)
        .padding(.bottom, 28)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.studioSage, in: band)
        .overlay(alignment: .bottom) {
            band.stroke(Color.studioInk, lineWidth: StudioStroke.width)
                .mask(alignment: .bottom) { Rectangle().frame(height: CornerRadius.sheet + StudioStroke.width) }
        }
    }

    private var band: UnevenRoundedRectangle {
        UnevenRoundedRectangle(bottomLeadingRadius: CornerRadius.sheet, bottomTrailingRadius: CornerRadius.sheet)
    }

    @ViewBuilder private var importButton: some View {
        if isImporting {
            ProgressView()
                .tint(Color.studioCream)
                .frame(width: 44, height: 44)
                .background(Color.studioInk, in: Circle())
                .accessibilityLabel("Importing")
        } else {
            StudioCircleButton(systemImage: "plus", label: "Import books", isFilled: true, action: importBooks)
        }
    }
}

#if DEBUG
    private struct HeaderPreview: View {
        @FocusState private var isFocused: Bool

        var body: some View {
            VStack {
                LibraryHeader(
                    title: "Good evening", subtitle: "6 books, 2 reading, 4 day streak", searchText: .constant(""),
                    isSearchFocused: $isFocused, sort: .constant(.recommended), filter: .constant(LibraryFilter()), facts: .preview,
                    isImporting: false, isSelecting: false, importBooks: {}, showStats: {}, showSettings: {}, toggleSelecting: {})
                Spacer()
            }
            .background(Color.studioCream)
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
