import SwiftUI

struct EditProfileView: View {
    let sessionManager: AuthSessionManager
    let profile: Profile
    @Environment(\.dismiss) private var dismiss
    @State private var username: String
    @State private var displayName: String
    @State private var bio: String
    @State private var accountVisibility: AccountVisibility
    @State private var defaultRatingVisibility: ContentVisibility
    @State private var errorMessage: String?
    @State private var isSaving = false

    init(sessionManager: AuthSessionManager, profile: Profile) {
        self.sessionManager = sessionManager
        self.profile = profile
        _username = State(initialValue: profile.username)
        _displayName = State(initialValue: profile.displayName)
        _bio = State(initialValue: profile.bio ?? "")
        _accountVisibility = State(initialValue: profile.accountVisibility)
        _defaultRatingVisibility = State(initialValue: profile.defaultRatingVisibility)
    }

    var body: some View {
        Form {
            Section("Identity") {
                TextField("Username", text: $username)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                TextField("Display name", text: $displayName)
                TextField("Bio", text: $bio, axis: .vertical)
                    .lineLimit(3...5)
            }
            Section("Visibility") {
                Picker("Profile", selection: $accountVisibility) {
                    ForEach(AccountVisibility.allCases, id: \.self) { Text($0.title).tag($0) }
                }
                Picker("Default rating", selection: $defaultRatingVisibility) {
                    ForEach(ContentVisibility.allCases, id: \.self) { Text($0.title).tag($0) }
                }
            }
            if let errorMessage {
                Section { Text(errorMessage).foregroundStyle(.red) }
            }
        }
        .navigationTitle("Edit profile")
        .toolbar {
            ToolbarItem(placement: .confirmationAction) {
                Button(isSaving ? "Saving…" : "Save") { save() }
                    .disabled(isSaving)
            }
        }
    }

    private func save() {
        if let error = ProfileValidation.validate(username: username, displayName: displayName, bio: bio) {
            errorMessage = error.localizedDescription
            return
        }
        isSaving = true
        errorMessage = nil
        let input = ProfileUpdateInput(
            username: username,
            displayName: displayName.trimmingCharacters(in: .whitespacesAndNewlines),
            bio: bio.isEmpty ? nil : bio,
            accountVisibility: accountVisibility,
            defaultRatingVisibility: defaultRatingVisibility
        )
        Task {
            do {
                try await sessionManager.updateProfile(input)
                dismiss()
            } catch {
                errorMessage = "Couldn’t save your profile. \(error.localizedDescription)"
            }
            isSaving = false
        }
    }
}
