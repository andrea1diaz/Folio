import SwiftUI
import UIKit

/// The system dictionary for a word or passage, with its own Done button.
struct DictionarySheet: UIViewControllerRepresentable {
    let term: String

    func makeUIViewController(context: Context) -> UIReferenceLibraryViewController {
        UIReferenceLibraryViewController(term: term)
    }

    func updateUIViewController(_ viewController: UIReferenceLibraryViewController, context: Context) {}
}

#if DEBUG
    #Preview("Dictionary") {
        Color.clear.sheet(isPresented: .constant(true)) { DictionarySheet(term: "circus").ignoresSafeArea() }
    }

    #Preview("Dark, largest text") {
        Color.clear.sheet(isPresented: .constant(true)) { DictionarySheet(term: "circus").ignoresSafeArea() }
            .preferredColorScheme(.dark)
            .dynamicTypeSize(.accessibility3)
    }
#endif
