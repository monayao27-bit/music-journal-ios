import SwiftUI

struct ProfileConnectionsView: View {
    let profileUserID: UUID
    let sessionManager: AuthSessionManager
    let service: (any RelationshipServing)?
    @State private var kind: ProfileRelationshipKind = .following
    @State private var profiles: [ProfileSearchResult] = []
    @State private var errorMessage: String?
    @State private var isLoading = true

    init(
        profileUserID: UUID,
        sessionManager: AuthSessionManager,
        service: (any RelationshipServing)? = nil
    ) {
        self.profileUserID = profileUserID
        self.sessionManager = sessionManager
        if let service {
            self.service = service
        } else {
            self.service = try? RelationshipService(client: SupabaseClientProvider.makeClient())
        }
    }

    var body: some View {
        VStack(spacing: 0) {
            Picker("Connections", selection: $kind) {
                ForEach(ProfileRelationshipKind.allCases, id: \.self) { kind in
                    Text(kind.title).tag(kind)
                }
            }
            .pickerStyle(.segmented)
            .padding()

            if isLoading {
                MJLoadingView(message: "Loading \(kind.rawValue)…")
            } else if let errorMessage {
                MJErrorView(message: errorMessage, retry: { Task { await load() } })
            } else if profiles.isEmpty {
                MJEmptyState(
                    title: "No \(kind.rawValue) yet",
                    message: "People will appear here when connections are made.",
                    systemImage: "person.2"
                )
            } else {
                List(profiles) { profile in
                    NavigationLink {
                        ProfileView(sessionManager: sessionManager, searchResult: profile)
                    } label: {
                        ProfileIdentityRow(profile: profile)
                    }
                }
                .listStyle(.plain)
            }
        }
        .navigationTitle("Connections")
        .task(id: kind) { await load() }
    }

    private func load() async {
        guard let service else {
            errorMessage = "Connections are unavailable. Check your Supabase configuration."
            isLoading = false
            return
        }
        isLoading = true
        errorMessage = nil
        do {
            profiles = try await service.fetchRelationships(profileUserID: profileUserID, kind: kind)
        } catch {
            errorMessage = error.localizedDescription
        }
        isLoading = false
    }
}

struct ProfileIdentityRow: View {
    let profile: ProfileSearchResult

    var body: some View {
        HStack(spacing: 12) {
            MJAvatar(initials: initials, size: 44, imageURL: profile.avatarURL)
            VStack(alignment: .leading, spacing: 2) {
                Text(profile.displayName).font(MJTypography.headline)
                Text("@\(profile.username)")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
        }
    }

    private var initials: String {
        profile.displayName.split(separator: " ").prefix(2).compactMap(\.first).map(String.init).joined().uppercased()
    }
}
