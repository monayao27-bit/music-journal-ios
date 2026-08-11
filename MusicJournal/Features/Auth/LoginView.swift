import SwiftUI

struct LoginView: View {
    let sessionManager: AuthSessionManager
    @State private var email = ""
    @State private var password = ""
    @State private var errorMessage: String?
    @State private var isLoading = false

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 16) {
                Spacer()
                Text("Sound Column").font(MJTypography.display(size: 38))
                Text("A quiet place for the music that stays with you.")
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
                    MJLoadingView(message: "Logging in…").frame(height: 52)
                } else {
                    MJButton(title: "Log in") { signIn() }
                        .disabled(email.isEmpty || password.isEmpty)
                }
                NavigationLink("Create an account") { SignupView(sessionManager: sessionManager) }
                    .frame(maxWidth: .infinity)
                Spacer()
            }
            .padding(24)
        }
    }

    private func signIn() {
        isLoading = true
        errorMessage = nil
        Task {
            do {
                try await sessionManager.signIn(email: email, password: password)
            } catch {
                errorMessage = error.localizedDescription
            }
            isLoading = false
        }
    }
}
