import SwiftUI

struct ProfileView: View {
    let sessionManager: AuthSessionManager
    var username: String?
    let initialProfile: Profile?
    let initialSearchResult: ProfileSearchResult?
    let relationshipService: (any RelationshipServing)?
    @State private var profile: Profile?
    @State private var errorMessage: String?
    @State private var isLoading = false
    @State private var recentLogs: [Log] = []
    @State private var recentReviews: [Review] = []
    @State private var draftReviews: [Review] = []
    @State private var pendingRequests: [Relationship] = []

    init(
        sessionManager: AuthSessionManager,
        username: String? = nil,
        profile: Profile? = nil,
        searchResult: ProfileSearchResult? = nil,
        relationshipService: (any RelationshipServing)? = nil
    ) {
        self.sessionManager = sessionManager
        self.username = username ?? profile?.username ?? searchResult?.username
        initialProfile = profile
        initialSearchResult = searchResult
        _profile = State(initialValue: profile)
        if let relationshipService {
            self.relationshipService = relationshipService
        } else {
            do {
                self.relationshipService = RelationshipService(client: try SupabaseClientProvider.makeClient())
            } catch {
                self.relationshipService = nil
            }
        }
    }

    private var isCurrentUser: Bool {
        (profile?.userID ?? initialSearchResult?.userID) == sessionManager.currentUserID
    }

    var body: some View {
        NavigationStack {
            Group {
                if isLoading {
                    MJLoadingView(message: "Loading profile…")
                } else if let errorMessage {
                    MJErrorView(message: errorMessage, retry: loadProfile)
                } else if let profile {
                    profileContent(profile)
                } else if let initialSearchResult {
                    limitedProfileContent(initialSearchResult)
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
            .task(id: username) { loadProfile() }
        }
    }

    private func limitedProfileContent(_ profile: ProfileSearchResult) -> some View {
        ScrollView {
            VStack(spacing: 24) {
                MJAvatar(initials: initials(for: profile.displayName), size: 84)
                VStack(spacing: 5) {
                    Text(profile.displayName).font(.title2.weight(.medium))
                    Text("@\(profile.username)").foregroundStyle(.secondary)
                }
                if !isCurrentUser {
                    FollowProfileButton(userID: profile.userID, service: relationshipService)
                }
                MJCard {
                    MJEmptyState(
                        title: profile.accountVisibility == .private
                            ? "This profile is private"
                            : "This profile is unavailable",
                        message: profile.accountVisibility == .private
                            ? "Send a follow request to see shared activity."
                            : "Profile details are unavailable right now.",
                        systemImage: "lock"
                    )
                }
            }
            .padding(20)
        }
        .accessibilityIdentifier("limited-profile-content")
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
                if !isCurrentUser {
                    FollowProfileButton(userID: profile.userID, service: relationshipService)
                }
                if isCurrentUser, !pendingRequests.isEmpty {
                    MJCard {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Follow requests").font(.title3.weight(.medium))
                            ForEach(pendingRequests) { request in
                                VStack(alignment: .leading, spacing: 8) {
                                    Text("Request from \(request.followerID.uuidString.prefix(8))")
                                        .font(.subheadline)
                                    HStack {
                                        Button("Decline") { respond(to: request, accept: false) }
                                            .buttonStyle(.bordered)
                                        Button("Accept") { respond(to: request, accept: true) }
                                            .buttonStyle(.borderedProminent)
                                    }
                                }
                                Divider()
                            }
                        }
                    }
                }
                MJCard {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Recent logs").font(.title3.weight(.medium))
                        if recentLogs.isEmpty {
                            MJEmptyState(
                                title: isCurrentUser
                                    ? "Your music journal will appear here."
                                    : "No public listening logs yet.",
                                message: isCurrentUser
                                    ? "Log a listen to start your story."
                                    : "Public listening logs will appear here.",
                                systemImage: "book.closed"
                            )
                        } else {
                            ForEach(recentLogs) { log in
                                LogRow(log: log)
                                Divider()
                            }
                        }
                    }
                }
                if isCurrentUser, !draftReviews.isEmpty {
                    MJCard {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Drafts").font(.title3.weight(.medium))
                            ForEach(draftReviews) { review in
                                NavigationLink {
                                    ReviewEditorView(
                                        musicWorkID: review.musicWorkID,
                                        review: review,
                                        onSaved: { _ in
                                            Task { @MainActor in
                                                await loadRecentJournal()
                                            }
                                        }
                                    )
                                } label: {
                                    ReviewRow(review: review)
                                }
                                .buttonStyle(.plain)
                                Divider()
                            }
                        }
                    }
                }
                MJCard {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Reviews").font(.title3.weight(.medium))
                        if recentReviews.isEmpty {
                            MJEmptyState(
                                title: isCurrentUser
                                    ? "Your published reviews will appear here."
                                    : "No published reviews yet.",
                                message: isCurrentUser
                                    ? "Write about an album when you have more to say."
                                    : "Published reviews will appear here.",
                                systemImage: "doc.richtext"
                            )
                        } else {
                            ForEach(recentReviews) { review in
                                NavigationLink {
                                    ReviewDetailView(reviewID: review.id, review: review)
                                } label: {
                                    ReviewRow(review: review)
                                }
                                .buttonStyle(.plain)
                                Divider()
                            }
                        }
                    }
                }
            }
            .padding(20)
        }
    }

    private func loadProfile() {
        if let initialProfile {
            profile = initialProfile
            Task {
                await loadRecentJournal()
                await loadPendingRequests()
            }
            return
        }
        if let initialSearchResult {
            isLoading = true
            Task {
                do {
                    let client = try SupabaseClientProvider.makeClient()
                    profile = try await ProfileService(client: client).fetchProfile(username: initialSearchResult.username)
                    if profile != nil {
                        await loadRecentJournal()
                        await loadPendingRequests()
                    }
                } catch {
                    // The limited search result remains safe to display when full access is denied.
                    profile = nil
                }
                isLoading = false
            }
            return
        }
        if username == nil {
            profile = sessionManager.currentProfile
            Task {
                await loadRecentJournal()
                await loadPendingRequests()
            }
            return
        }
        guard let username else { return }
        isLoading = true
        errorMessage = nil
        Task {
            do {
                let client = try SupabaseClientProvider.makeClient()
                profile = try await ProfileService(client: client).fetchProfile(username: username)
                await loadRecentJournal()
                await loadPendingRequests()
            } catch {
                errorMessage = error.localizedDescription
            }
            isLoading = false
        }
    }

    private func loadRecentJournal() async {
        guard let username = profile?.username else {
            recentLogs = []
            recentReviews = []
            draftReviews = []
            return
        }
        do {
            let client = try SupabaseClientProvider.makeClient()
            recentLogs = try await LogService(client: client).fetchProfileLogs(username: username)
        } catch {
            recentLogs = []
        }
        do {
            let client = try SupabaseClientProvider.makeClient()
            let reviews = try await ReviewService(client: client).fetchProfileReviews(username: username)
            recentReviews = reviews.filter { $0.status == .published }
            draftReviews = isCurrentUser ? reviews.filter { $0.status == .draft } : []
        } catch {
            recentReviews = []
            draftReviews = []
        }
    }

    private func loadPendingRequests() async {
        guard isCurrentUser, let relationshipService else {
            pendingRequests = []
            return
        }
        do {
            pendingRequests = try await relationshipService.fetchPendingRequests()
        } catch {
            pendingRequests = []
        }
    }

    private func respond(to request: Relationship, accept: Bool) {
        guard let relationshipService else { return }
        Task {
            do {
                try await relationshipService.respondToRequest(
                    relationshipID: request.id,
                    accept: accept
                )
                await loadPendingRequests()
            } catch {
                // Keep the request visible so the owner can try again.
            }
        }
    }

    private func initials(for name: String) -> String {
        name.split(separator: " ").prefix(2).compactMap(\.first).map(String.init).joined().uppercased()
    }
}
