import SwiftUI

struct SettingsView: View {
    let sessionManager: AuthSessionManager
    @State private var errorMessage: String?
    @State private var isSigningOut = false

    var body: some View {
        NavigationStack {
            List {
                Section("Appearance") {
                    NavigationLink("Theme and accent") {
                        AppearanceSettingsView(sessionManager: sessionManager)
                    }
                }
                Section("Account") {
                    Button(role: .destructive) {
                        signOut()
                    } label: {
                        Text(isSigningOut ? "Logging out…" : "Log out")
                    }
                    .disabled(isSigningOut)
                }
                if let errorMessage {
                    Section { Text(errorMessage).foregroundStyle(.red) }
                }
            }
            .navigationTitle("Settings")
        }
    }

    private func signOut() {
        isSigningOut = true
        errorMessage = nil
        Task {
            do {
                try await sessionManager.signOut()
            } catch {
                errorMessage = error.localizedDescription
            }
            isSigningOut = false
        }
    }
}
