import Foundation
import Observation

@MainActor
@Observable
final class AuthSessionManager {
    private let authService: AuthService?
    private let profileService: ProfileService?

    private(set) var authState: AppAuthState = .loading
    private(set) var currentProfile: Profile?
    private(set) var currentUserID: UUID?
    private(set) var configurationError: String?

    init() {
        do {
            let client = try SupabaseClientProvider.makeClient()
            authService = AuthService(client: client)
            profileService = ProfileService(client: client)
        } catch {
            authService = nil
            profileService = nil
            configurationError = error.localizedDescription
            authState = .signedOut
        }
    }

    func restoreSession() async {
        guard let authService else {
            authState = .signedOut
            return
        }

        authState = .loading
        do {
            currentUserID = try await authService.currentUserId()
            guard currentUserID != nil else {
                currentProfile = nil
                authState = .signedOut
                return
            }
            try await refreshProfileRoute()
        } catch {
            currentProfile = nil
            currentUserID = nil
            authState = .signedOut
        }
    }

    func signIn(email: String, password: String) async throws {
        guard let authService else { throw ConfigurationError.unavailable(configurationError) }
        try await authService.signIn(email: email, password: password)
        currentUserID = try await authService.currentUserId()
        try await refreshProfileRoute()
    }

    func signUp(email: String, password: String) async throws {
        guard let authService else { throw ConfigurationError.unavailable(configurationError) }
        try await authService.signUp(email: email, password: password)
        currentUserID = try await authService.currentUserId()
        guard currentUserID != nil else { throw AuthFlowError.emailConfirmationRequired }
        authState = .signedInNeedsProfile
    }

    func createProfile(_ input: ProfileInput) async throws {
        guard let profileService else { throw ConfigurationError.unavailable(configurationError) }
        currentProfile = try await profileService.createProfile(input)
        syncAccentColor()
        authState = .signedIn
    }

    func updateProfile(_ input: ProfileUpdateInput) async throws {
        guard let profileService else { throw ConfigurationError.unavailable(configurationError) }
        currentProfile = try await profileService.updateProfile(input)
        syncAccentColor()
        authState = .signedIn
    }

    func signOut() async throws {
        guard let authService else { return }
        try await authService.signOut()
        currentProfile = nil
        currentUserID = nil
        authState = .signedOut
    }

    private func refreshProfileRoute() async throws {
        guard let profileService else { throw ConfigurationError.unavailable(configurationError) }
        currentProfile = try await profileService.fetchCurrentUserProfile()
        syncAccentColor()
        authState = currentProfile == nil ? .signedInNeedsProfile : .signedIn
    }

    private func syncAccentColor() {
        if let accentColor = currentProfile?.accentColor {
            UserDefaults.standard.set(accentColor.rawValue, forKey: "accent_color")
        }
    }
}

enum ConfigurationError: LocalizedError {
    case unavailable(String?)

    var errorDescription: String? {
        switch self {
        case let .unavailable(message): message ?? "Supabase configuration is unavailable."
        }
    }
}

enum AuthFlowError: LocalizedError {
    case emailConfirmationRequired

    var errorDescription: String? {
        "Check your email to confirm your account, then log in."
    }
}
