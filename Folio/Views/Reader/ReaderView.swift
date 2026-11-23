import OSLog
import ReadiumShared
import SwiftData
import SwiftUI

struct ReaderView: View {
    let book: Book

    private enum Phase {
        case loading
        case ready(Publication)
        case failed
    }

    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    @Environment(\.scenePhase) private var scenePhase
    @State private var phase = Phase.loading
    @State private var saver: ProgressSaver?
    @State private var progress = 0.0
    @State private var controlsAreShown = true

    var body: some View {
        ZStack(alignment: .top) {
            Color.pageCream.ignoresSafeArea()
            switch phase {
            case .loading:
                ProgressView().tint(Color.ink)
            case .failed:
                ContentUnavailableView(
                    "Couldn't open this book", systemImage: "exclamationmark.triangle",
                    description: Text("The file may be damaged or protected."))
            case .ready(let publication):
                EPUBNavigatorView(
                    publication: publication, initialLocatorJSON: book.lastLocatorJSON,
                    onLocationChange: { json, value in
                        progress = value
                        if let json { saver?.record(locatorJSON: json, progress: value) }
                    },
                    onFailure: { phase = .failed },
                    onTap: { withAnimation(.easeInOut(duration: 0.2)) { controlsAreShown.toggle() } }
                )
                .ignoresSafeArea()
            }
            if controlsAreShown { topBar }
        }
        .task {
            saver = ProgressSaver(book: book, context: context)
            book.lastOpenedAt = .now
            do {
                phase = .ready(try await PublicationLoader.open(LibraryStorage.shared.bookURL(fileName: book.fileName)))
            } catch {
                AppLog.files.error("Open failed: \(error.localizedDescription, privacy: .public)")
                phase = .failed
            }
        }
        .onDisappear { saver?.flush() }
        .onChange(of: scenePhase) {
            if scenePhase != .active { saver?.flush() }
        }
        .statusBarHidden(!controlsAreShown)
    }

    private var topBar: some View {
        HStack(spacing: 12) {
            Button {
                dismiss()
            } label: {
                Image(systemName: "chevron.down")
                    .font(.title3.weight(.semibold))
                    .foregroundStyle(Color.ink)
                    .frame(width: 48, height: 48)
                    .background(Color.cardCream, in: Circle())
            }
            .accessibilityLabel("Close book")
            Text(book.title)
                .font(.rowTitle)
                .foregroundStyle(Color.ink)
                .lineLimit(1)
                .frame(maxWidth: .infinity)
            Text(progress, format: .percent.precision(.fractionLength(0)))
                .font(.chip)
                .foregroundStyle(Color.ink)
                .padding(.horizontal, 12)
                .frame(height: 48)
                .background(Color.cardCream, in: Capsule())
                .accessibilityLabel("\(Int(progress * 100)) percent read")
        }
        .padding(.horizontal, 24)
        .padding(.top, 8)
        .transition(.opacity)
    }
}
