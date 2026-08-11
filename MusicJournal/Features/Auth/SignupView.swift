import SwiftUI

struct SignupView: View {
    let sessionManager: AuthSessionManager
    @State private var email = ""
    @State private var password = ""
    @State private var errorMessage: String?
    @State private var isLoading = false

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Begin your Sound Column").font(MJTypography.display(size: 34))
            Text("Start with the music that moves you.")
                .font(MJTypography.personalVoice)
                .foregroundStyle(.secondary)
            MJTextField(title: "Email", text: $email, prompt: "Email")
                .keyboardType(.emailAddress)
            SecureField("Password", text: $password)
                .mjFieldStyle()
            if let errorMessage {
                MJErrorView(message: errorMessage)
            }
            if isLoading {
                MJLoadingView(message: "Creating account…").frame(height: 52)
            } else {
                MJButton(title: "Sign up") { signUp() }
                    .disabled(email.isEmpty || password.isEmpty)
            }
            Spacer()
        }
        .padding(24)
        .navigationTitle("Sign up")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func signUp() {
        isLoading = true
        errorMessage = nil
        Task {
            do {
                try await sessionManager.signUp(email: email, password: password)
            } catch {
                errorMessage = error.localizedDescription
            }
            isLoading = false
        }
    }
}
