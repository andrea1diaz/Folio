import SwiftUI

/// Round icon buttons that switch library sections: a full-height rail down the side on iPad, a bar along the bottom on iPhone.
struct SectionRail: View {
    @Binding var selection: LibrarySection
    let isVertical: Bool

    var body: some View {
        let layout = isVertical ? AnyLayout(VStackLayout(spacing: 14)) : AnyLayout(HStackLayout(spacing: 14))
        layout {
            ForEach(LibrarySection.allCases) { section in
                Button {
                    selection = section
                } label: {
                    Image(systemName: section.symbol)
                        .font(.title3)
                        .foregroundStyle(selection == section ? Color.studioInk : Color.studioInkSoft)
                        .frame(width: 48, height: 48)
                        .background(selection == section ? Color.studioSage : Color.clear, in: Circle())
                        .overlay {
                            if selection == section { Circle().strokeBorder(Color.studioInk, lineWidth: StudioStroke.width) }
                        }
                }
                .accessibilityLabel(section.title)
                .accessibilityAddTraits(selection == section ? .isSelected : [])
            }
            if isVertical { Spacer() }
        }
        .padding(isVertical ? .vertical : .horizontal, 24)
        .frame(width: isVertical ? 80 : nil)
        .frame(maxWidth: isVertical ? nil : .infinity, maxHeight: isVertical ? .infinity : nil)
        .background(Color.studioPaper.ignoresSafeArea())
        .overlay(alignment: isVertical ? .trailing : .top) {
            Rectangle()
                .fill(Color.studioInk)
                .frame(width: isVertical ? StudioStroke.width : nil, height: isVertical ? nil : StudioStroke.width)
                .ignoresSafeArea()
        }
    }
}

#if DEBUG
    #Preview("Rail") {
        HStack(spacing: 0) {
            SectionRail(selection: .constant(.reading), isVertical: true)
            Spacer()
        }
        .background(Color.studioCream)
    }

    #Preview("Bar, dark, largest text") {
        VStack {
            Spacer()
            SectionRail(selection: .constant(.all), isVertical: false)
        }
        .background(Color.studioCream)
        .preferredColorScheme(.dark)
        .dynamicTypeSize(.accessibility3)
    }
#endif
