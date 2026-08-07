import SwiftUI

struct AppRouter: View {
    // Stage 0 deliberately uses a static route; no session or auth work occurs here.
    private let authState: AppAuthState = .signedIn

    var body: some View {
        Group {
            switch authState {
            case .loading:
                MJLoadingView(message: "Opening your journal…")
            case .signedOut:
                LoginView()
            case .signedInNeedsProfile:
                OnboardingProfileView()
            case .signedIn:
                MainTabView()
            }
        }
    }
}

private struct MainTabView: View {
    var body: some View {
        TabView {
            HomeView()
                .tabItem { Label("Home", systemImage: "house") }

            MusicSearchView()
                .tabItem { Label("Search", systemImage: "magnifyingglass") }

            ProfileView()
                .tabItem { Label("Profile", systemImage: "person") }

            SettingsView()
                .tabItem { Label("Settings", systemImage: "gearshape") }
        }
        .tint(.primary)
    }
}
