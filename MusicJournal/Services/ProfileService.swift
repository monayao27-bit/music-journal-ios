import Foundation
import Supabase

struct ProfileService {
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
