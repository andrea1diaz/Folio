import SwiftUI

/// The Hardcover token, kept in the Keychain on this device.
struct SettingsView: View {
    var tokens: any TokenStore = KeychainTokenStore.hardcover

    @Environment(\.dismiss) private var dismiss
    @State private var draft = ""
    @State private var hasToken = false
    @State private var saveFailed = false

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            SheetHeader(title: "Settings", onClose: { dismiss() })
            VStack(alignment: .leading, spacing: 12) {
                Text("Hardcover").font(.rowTitle).foregroundStyle(Color.ink).accessibilityAddTraits(.isHeader)
                Text("Paste the token from your Hardcover account settings to get its score and tags. It stays in this device's Keychain.")
                    .font(.subheadline)
                    .foregroundStyle(Color.inkSoft)
                SecureField("Hardcover token", text: $draft)
                    .textContentType(.password)
                    .autocorrectionDisabled()
                    .textInputAutocapitalization(.never)
                    .foregroundStyle(Color.ink)
                    .padding(.horizontal, 16)
                    .frame(minHeight: 48)
                    .background(Color.fieldCream, in: Capsule())
                Text(saveFailed ? "Couldn't save the token. Try again." : hasToken ? "A token is saved" : "No token saved")
                    .font(.chip)
                    .foregroundStyle(saveFailed ? Color.ink : Color.inkSoft)
                ViewThatFits(in: .horizontal) {
                    HStack(spacing: 12) { buttons }
                    VStack(spacing: 12) { buttons }
                }
            }
            .cardSurface()
            Spacer(minLength: 0)
        }
        .padding(24)
        .readerSheetStyle()
        .presentationDetents([.medium, .large])
        .onAppear { hasToken = tokens.token() != nil }
    }

    @ViewBuilder private var buttons: some View {
        if hasToken {
            Button {
                tokens.remove()
                hasToken = false
            } label: {
                Text("Remove token")
                    .font(.capsuleButton)
                    .foregroundStyle(Color.ink)
                    .frame(maxWidth: .infinity, minHeight: 48)
                    .background(Color.fieldCream, in: Capsule())
            }
        }
        Button {
            saveFailed = !tokens.save(draft.trimmingCharacters(in: .whitespacesAndNewlines))
            if !saveFailed {
                draft = ""
                hasToken = true
            }
        } label: {
            Text("Save token")
                .font(.capsuleButton)
                .foregroundStyle(Color.onAccent)
                .frame(maxWidth: .infinity, minHeight: 48)
                .background(Color.accentCoral, in: Capsule())
        }
        .disabled(draft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
        .opacity(draft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? 0.5 : 1)
    }
}

#if DEBUG
    #Preview("Settings") {
        Color.clear.sheet(isPresented: .constant(true)) { SettingsView(tokens: PreviewData.tokens) }
    }

    #Preview("Dark, largest text") {
        Color.clear.sheet(isPresented: .constant(true)) { SettingsView(tokens: PreviewData.tokens) }
            .preferredColorScheme(.dark)
            .dynamicTypeSize(.accessibility3)
    }
#endif
