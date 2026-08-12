import PhotosUI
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
    @State private var avatarItem: PhotosPickerItem?
    @State private var coverItem: PhotosPickerItem?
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
            Section("Profile images") {
                profileImagePreview
                PhotosPicker(selection: $avatarItem, matching: .images) {
                    Label("Choose profile picture", systemImage: "person.crop.circle")
                }
                PhotosPicker(selection: $coverItem, matching: .images) {
                    Label("Choose cover image", systemImage: "photo.on.rectangle")
                }
            }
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

    private var profileImagePreview: some View {
        HStack(spacing: 14) {
            MJAvatar(
                initials: initials,
                size: 58,
                imageURL: profile.avatarURL
            )
            VStack(alignment: .leading, spacing: 4) {
                Text("Your profile images")
                Text("JPEG images are uploaded privately by your account before their public profile URL is saved.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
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
        Task {
            do {
                let client = try SupabaseClientProvider.makeClient()
                let imageService = ImageUploadService(client: client)
                let avatarURL = try await uploadedURL(for: avatarItem, using: imageService, kind: .avatar) ?? profile.avatarURL
                let coverImageURL = try await uploadedURL(for: coverItem, using: imageService, kind: .cover) ?? profile.coverImageURL
                let input = ProfileUpdateInput(
                    username: username,
                    displayName: displayName.trimmingCharacters(in: .whitespacesAndNewlines),
                    bio: bio.isEmpty ? nil : bio,
                    accountVisibility: accountVisibility,
                    defaultRatingVisibility: defaultRatingVisibility,
                    avatarURL: avatarURL,
                    coverImageURL: coverImageURL,
                    accentColor: profile.accentColor
                )
                try await sessionManager.updateProfile(input)
                dismiss()
            } catch {
                errorMessage = "Couldn’t save your profile. \(error.localizedDescription)"
            }
            isSaving = false
        }
    }

    private enum ImageKind { case avatar, cover }

    private func uploadedURL(
        for item: PhotosPickerItem?,
        using service: ImageUploadService,
        kind: ImageKind
    ) async throws -> URL? {
        guard let data = try await item?.loadTransferable(type: Data.self) else { return nil }
        switch kind {
        case .avatar: return try await service.uploadAvatar(imageData: data)
        case .cover: return try await service.uploadCoverImage(imageData: data)
        }
    }

    private var initials: String {
        displayName.split(separator: " ").prefix(2).compactMap(\.first).map(String.init).joined().uppercased()
    }
}
