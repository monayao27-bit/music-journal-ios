import SwiftUI

struct AppRouter: View {
    @State private var sessionManager = AuthSessionManager()

    var body: some View {
        if ProcessInfo.processInfo.arguments.contains("--ui-test-search-empty") {
            MusicSearchView(service: UITestMusicCatalogueService(hasSearchResult: false))
        } else if ProcessInfo.processInfo.arguments.contains("--ui-test-search-result") {
            MusicSearchView(service: UITestMusicCatalogueService(hasSearchResult: true))
        } else {
            Group {
                switch sessionManager.authState {
                case .loading:
                    MJLoadingView(message: "Opening your journal…")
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

private struct MainTabView: View {
    let sessionManager: AuthSessionManager

    var body: some View {
        TabView {
            HomeView(sessionManager: sessionManager)
                .tabItem { Label("Home", systemImage: "house") }

            MusicSearchView()
                .tabItem { Label("Search", systemImage: "magnifyingglass") }

            ProfileView(sessionManager: sessionManager)
                .tabItem { Label("Profile", systemImage: "person") }

            SettingsView(sessionManager: sessionManager)
                .tabItem { Label("Settings", systemImage: "gearshape") }
        }
        .tint(.primary)
    }
}
