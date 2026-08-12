import SwiftUI

struct AppRouter: View {
    @State private var sessionManager = AuthSessionManager()

    var body: some View {
        if ProcessInfo.processInfo.arguments.contains("--ui-test-search-empty") {
            MusicSearchView(service: UITestMusicCatalogueService(hasSearchResult: false))
        } else if ProcessInfo.processInfo.arguments.contains("--ui-test-search-result") {
            MusicSearchView(service: UITestMusicCatalogueService(hasSearchResult: true))
        } else if ProcessInfo.processInfo.arguments.contains("--ui-test-save") {
            MusicDetailView(
                musicWorkID: UUID(uuidString: "11111111-1111-1111-1111-111111111111")!,
                service: UITestMusicCatalogueService(hasSearchResult: true),
                savesService: UITestSavesService()
            )
        } else if ProcessInfo.processInfo.arguments.contains("--ui-test-review-editor") {
            UITestReviewEditorHost()
        } else if ProcessInfo.processInfo.arguments.contains("--ui-test-follow") {
            FollowProfileButton(
                userID: UUID(uuidString: "99999999-9999-9999-9999-999999999999")!,
                service: UITestRelationshipService()
            )
        } else if ProcessInfo.processInfo.arguments.contains("--ui-test-connections") {
            NavigationStack {
                ProfileConnectionsView(
                    profileUserID: UUID(uuidString: "99999999-9999-9999-9999-999999999999")!,
                    sessionManager: AuthSessionManager(),
                    service: UITestRelationshipService()
                )
            }
        } else if ProcessInfo.processInfo.arguments.contains("--ui-test-feed") {
            HomeView(sessionManager: AuthSessionManager(), feedService: UITestFeedService())
        } else if ProcessInfo.processInfo.arguments.contains("--ui-test-profile-search") {
            ProfileSearchView(
                sessionManager: AuthSessionManager(),
                service: UITestProfileSearchService(),
                relationshipService: UITestRelationshipService()
            )
        } else if ProcessInfo.processInfo.arguments.contains("--ui-test-private-profile-search") {
            ProfileSearchView(
                sessionManager: AuthSessionManager(),
                service: UITestProfileSearchService(accountVisibility: .private),
                relationshipService: UITestPrivateRelationshipService()
            )
        } else {
            Group {
                switch sessionManager.authState {
                case .loading:
                    MJLoadingView(message: "Opening Sound Column…")
                case .signedOut:
                    LoginView(sessionManager: sessionManager)
                case .signedInNeedsProfile:
                    OnboardingProfileView(sessionManager: sessionManager)
                case .signedIn:
                    MainTabView(sessionManager: sessionManager)
                }
            }
            .task { await sessionManager.restoreSession() }
        }
    }
}

private struct UITestReviewEditorHost: View {
    private let musicWorkID = UUID(uuidString: "44444444-4444-4444-4444-444444444444")!
    @State private var savedStatus: ReviewStatus?

    var body: some View {
        ZStack(alignment: .bottom) {
            ReviewEditorView(
                musicWorkID: musicWorkID,
                service: UITestReviewService(),
                onSaved: { review in savedStatus = review.status }
            )
            if let savedStatus {
                Text(savedStatus == .draft ? "Saved draft" : "Published review")
                    .padding(12)
                    .background(.regularMaterial, in: Capsule())
                    .padding(.bottom, 24)
                    .accessibilityIdentifier("review-save-result")
            }
        }
    }
}

private struct MainTabView: View {
    let sessionManager: AuthSessionManager

    var body: some View {
        TabView {
            HomeView(sessionManager: sessionManager)
                .tabItem { Label("Home", systemImage: "house") }

            MusicSearchView(sessionManager: sessionManager)
                .tabItem { Label("Search", systemImage: "magnifyingglass") }

            ProfileView(sessionManager: sessionManager)
                .tabItem { Label("Profile", systemImage: "person") }

            SettingsView(sessionManager: sessionManager)
                .tabItem { Label("Settings", systemImage: "gearshape") }
        }
    }
}
