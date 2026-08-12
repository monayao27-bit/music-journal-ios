import SwiftUI

struct AuthorProfileLink: View {
    let userID: UUID
    let sessionManager: AuthSessionManager
    @State private var profile: ProfileSearchResult?

    var body: some View {
        Group {
            if let profile {
                NavigationLink {
                    ProfileView(sessionManager: sessionManager, searchResult: profile)
                } label: {
                    HStack(spacing: 8) {
                        MJAvatar(initials: initials(for: profile.displayName), size: 28, imageURL: profile.avatarURL)
                        VStack(alignment: .leading, spacing: 1) {
                            Text(profile.displayName)
                                .font(.subheadline.weight(.medium))
                            Text("@\(profile.username)")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("author-profile-link")
            }
        }
        .task(id: userID) { await loadProfile() }
    }

    private func loadProfile() async {
        do {
            let client = try SupabaseClientProvider.makeClient()
            profile = try await ProfileService(client: client).fetchProfileSearchResult(userID: userID)
        } catch {
            profile = nil
        }
    }

    private func initials(for name: String) -> String {
        name.split(separator: " ").prefix(2).compactMap(\.first).map(String.init).joined().uppercased()
    }
}
