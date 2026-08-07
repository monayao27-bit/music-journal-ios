import SwiftUI

struct LoginView: View {
    @State private var email = ""
    @State private var password = ""

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 16) {
                Spacer()
                Text("Music Journal").font(.system(size: 38, weight: .medium, design: .serif))
                Text("A quiet place for the music that stays with you.")
                    .foregroundStyle(.secondary)
                MJTextField(title: "Email", text: $email, prompt: "Email")
                SecureField("Password", text: $password)
                    .padding(14)
                    .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                MJButton(title: "Log in") { }
                NavigationLink("Create an account") { SignupView() }
                    .frame(maxWidth: .infinity)
                Spacer()
            }
            .padding(24)
        }
    }
}
