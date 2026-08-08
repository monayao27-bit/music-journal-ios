import SwiftUI

struct ProfileView: View {
    let sessionManager: AuthSessionManager
    var username: String?
    @State private var profile: Profile?
    @State private var errorMessage: String?
    @State private var isLoading = false

    private var isCurrentUser: Bool {
        profile?.userID == sessionManager.currentUserID
    }

    var body: some View {
        NavigationStack {
            Group {
                if isLoading {
                    MJLoadingView(message: "Loading profile…")
                } else if let errorMessage {
                    MJErrorView(message: errorMessage) {
                        await loadProfile()
                    }
                } else if let profile {
                    profileContent(profile)
                } else {
                    MJEmptyState(
                        title: "Profile not found",
                        message: "This profile is unavailable or private.",
                        systemImage: "person.crop.circle.badge.questionmark"
                    )
                }
            }
            .navigationTitle("Profile")
            .toolbar {
                if isCurrentUser, let profile {
                    NavigationLink("Edit") {
                        EditProfileView(sessionManager: sessionManager, profile: profile)
                    }
                }
            }
            .task(id: username) { await loadProfile() }
        }
    }

    @ViewBuilder
    private func profileContent(_ profile: Profile) -> some View {
        ScrollView {
            VStack(spacing: 24) {
                MJAvatar(initials: initials(for: profile.displayName), size: 84)
                VStack(spacing: 5) {
                    Text(profile.displayName).font(.title2.weight(.medium))
                    Text("@\(profile.username)").foregroundStyle(.secondary)
                    if let bio = profile.bio, !bio.isEmpty {
                        Text(bio).multilineTextAlignment(.center).padding(.top, 4)
                    }
                }
                MJCard {
                    MJEmptyState(
                        title: "Your music journal will appear here.",
                        message: "Ratings and listening logs arrive in a later stage.",
                        systemImage: "book.closed"
                    )
                }
            }
            .padding(20)
        }
    }

    private func loadProfile() async {
        if username == nil {
            profile = sessionManager.currentProfile
            return
        }
        guard let username else { return }
        isLoading = true
        errorMessage = nil
        do {
            let client = try SupabaseClientProvider.makeClient()
            profile = try await ProfileService(client: client).fetchProfile(username: username)
        } catch {
            errorMessage = error.localizedDescription
        }
        isLoading = false
    }

    private func initials(for name: String) -> String {
        name.split(separator: " ").prefix(2).compactMap(\.first).map(String.init).joined().uppercased()
    }
}
