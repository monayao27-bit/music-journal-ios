import SwiftUI

struct ProfileSearchView: View {
    let sessionManager: AuthSessionManager
    let service: (any ProfileSearching)?
    let relationshipService: (any RelationshipServing)?

    @State private var query = ""
    @State private var results: [ProfileSearchResult] = []
    @State private var errorMessage: String?
    @State private var hasSearched = false
    @State private var isLoading = false

    init(
        sessionManager: AuthSessionManager,
        service: (any ProfileSearching)? = nil,
        relationshipService: (any RelationshipServing)? = nil
    ) {
        self.sessionManager = sessionManager
        self.relationshipService = relationshipService
        if let service {
            self.service = service
        } else {
            do {
                self.service = ProfileService(client: try SupabaseClientProvider.makeClient())
            } catch {
                self.service = nil
            }
        }
    }

    var body: some View {
        Group {
            if isLoading {
                MJLoadingView(message: "Finding people…")
            } else if let errorMessage {
                MJErrorView(message: errorMessage, retry: { Task { await search() } })
            } else if hasSearched, results.isEmpty {
                MJEmptyState(
                    title: "No profiles found",
                    message: "Try a different username.",
                    systemImage: "person.crop.circle.badge.questionmark"
                )
            } else if results.isEmpty {
                MJEmptyState(
                    title: "Find people by username",
                    message: "Search a username to visit a profile or follow someone.",
                    systemImage: "person.2"
                )
            } else {
                List(results) { profile in
                    NavigationLink {
                        ProfileView(
                            sessionManager: sessionManager,
                            searchResult: profile,
                            relationshipService: relationshipService
                        )
                    } label: {
                        ProfileSearchResultRow(profile: profile)
                    }
                    .accessibilityIdentifier("profile-search-result")
                }
                .listStyle(.plain)
            }
        }
        .navigationTitle("People")
        .navigationBarTitleDisplayMode(.inline)
        .searchable(text: $query, prompt: "Username")
        .onSubmit(of: .search) { Task { await search() } }
        .toolbar {
            Button("Search") { Task { await search() } }
                .disabled(query.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
        }
    }

    private func search() async {
        guard let service else {
            errorMessage = "People search is unavailable. Check your Supabase configuration."
            return
        }
        isLoading = true
        errorMessage = nil
        do {
            results = try await service.searchProfiles(usernamePrefix: query)
            hasSearched = true
        } catch {
            errorMessage = error.localizedDescription
        }
        isLoading = false
    }
}

private struct ProfileSearchResultRow: View {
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
        profile.displayName
            .split(separator: " ")
            .prefix(2)
            .compactMap(\.first)
            .map(String.init)
            .joined()
            .uppercased()
    }
}
