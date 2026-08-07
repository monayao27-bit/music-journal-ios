import SwiftUI

struct OnboardingProfileView: View {
    let sessionManager: AuthSessionManager
    @State private var username = ""
    @State private var displayName = ""
    @State private var bio = ""
    @State private var accountVisibility: AccountVisibility = .public
    @State private var errorMessage: String?
    @State private var isSaving = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    Text("Make it yours")
                        .font(.system(size: 36, weight: .medium, design: .serif))
                    Text("A few details, then your journal is ready.")
                        .foregroundStyle(.secondary)
                    fieldLabel("Username")
                    MJTextField(title: "Username", text: $username, prompt: "your.name")
                    fieldLabel("Display name")
                    MJTextField(title: "Display name", text: $displayName, prompt: "Name")
                    fieldLabel("Bio (optional)")
                    TextField("A little about your taste", text: $bio, axis: .vertical)
                        .lineLimit(3...5)
                        .padding(14)
                        .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                    Picker("Profile visibility", selection: $accountVisibility) {
                        ForEach(AccountVisibility.allCases, id: \.self) { visibility in
                            Text(visibility.title).tag(visibility)
                        }
                    }
                    .pickerStyle(.segmented)
                    if let errorMessage { MJErrorView(message: errorMessage) }
                    if isSaving {
                        MJLoadingView(message: "Saving profile…").frame(height: 56)
                    } else {
                        MJButton(title: "Create profile") { createProfile() }
                    }
                }
                .padding(24)
            }
        }
    }

    private func fieldLabel(_ value: String) -> some View {
        Text(value).font(.subheadline.weight(.medium))
    }

    private func createProfile() {
        if let error = ProfileValidation.validate(username: username, displayName: displayName, bio: bio) {
            errorMessage = error.localizedDescription
            return
        }
        guard let userID = sessionManager.currentUserID else {
            errorMessage = "Your session has expired. Please log in again."
            return
        }

        isSaving = true
        errorMessage = nil
        let input = ProfileInput(
            userID: userID,
            username: username,
            displayName: displayName.trimmingCharacters(in: .whitespacesAndNewlines),
            bio: bio.isEmpty ? nil : bio,
            accountVisibility: accountVisibility
        )
        Task {
            do {
                try await sessionManager.createProfile(input)
            } catch {
                errorMessage = "Couldn’t create your profile. \(error.localizedDescription)"
            }
            isSaving = false
        }
    }
}
