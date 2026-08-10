import Foundation
import Supabase

protocol ProfileSearching {
    func searchProfiles(usernamePrefix: String) async throws -> [ProfileSearchResult]
}

struct ProfileService: ProfileSearching {
    private let client: SupabaseClient

    init(client: SupabaseClient) {
        self.client = client
    }

    func fetchCurrentUserProfile() async throws -> Profile? {
        guard let userID = try await AuthService(client: client).currentUserId() else { return nil }
        return try await client
            .from("profiles")
            .select()
            .eq("user_id", value: userID.uuidString)
            .maybeSingle()
            .execute()
            .value
    }

    func fetchProfile(username: String) async throws -> Profile? {
        try await client
            .from("profiles")
            .select()
            .eq("username", value: username)
            .maybeSingle()
            .execute()
            .value
    }

    func fetchProfile(userID: UUID) async throws -> Profile? {
        try await client
            .from("profiles")
            .select()
            .eq("user_id", value: userID.uuidString)
            .maybeSingle()
            .execute()
            .value
    }

    func fetchProfileSearchResult(userID: UUID) async throws -> ProfileSearchResult? {
        try await client
            .from("profile_search_results")
            .select()
            .eq("user_id", value: userID.uuidString)
            .maybeSingle()
            .execute()
            .value
    }

    func searchProfiles(usernamePrefix: String) async throws -> [ProfileSearchResult] {
        let prefix = usernamePrefix
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .lowercased()
        guard !prefix.isEmpty else { return [] }

        let permittedCharacters = CharacterSet(charactersIn: "abcdefghijklmnopqrstuvwxyz0123456789_.")
        guard prefix.unicodeScalars.allSatisfy(permittedCharacters.contains) else { return [] }

        return try await client
            .from("profile_search_results")
            .select()
            .ilike("username", pattern: "\(prefix)%")
            .order("username")
            .limit(20)
            .execute()
            .value
    }

    func createProfile(_ input: ProfileInput) async throws -> Profile {
        try await client
            .from("profiles")
            .insert(input)
            .select()
            .single()
            .execute()
            .value
    }

    func updateProfile(_ input: ProfileUpdateInput) async throws -> Profile {
        guard let userID = try await AuthService(client: client).currentUserId() else {
            throw AuthServiceError.signedOut
        }

        return try await client
            .from("profiles")
            .update(input)
            .eq("user_id", value: userID.uuidString)
            .select()
            .single()
            .execute()
            .value
    }
}

enum AuthServiceError: LocalizedError {
    case signedOut

    var errorDescription: String? {
        "You need to be signed in to do that."
    }
}
