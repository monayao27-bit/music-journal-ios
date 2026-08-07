import SwiftUI

struct SignupView: View {
    @State private var email = ""
    @State private var password = ""

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Begin your journal").font(.largeTitle.weight(.medium))
            Text("Account creation arrives in Stage 1.").foregroundStyle(.secondary)
            MJTextField(title: "Email", text: $email, prompt: "Email")
            SecureField("Password", text: $password)
                .padding(14)
                .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
            MJButton(title: "Sign up") { }
            Spacer()
        }
        .padding(24)
        .navigationTitle("Sign up")
        .navigationBarTitleDisplayMode(.inline)
    }
}
