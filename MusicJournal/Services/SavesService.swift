import Foundation
import Supabase

protocol SavesServing {
    func saveWork(musicWorkID: UUID) async throws -> Save
    func removeSave(musicWorkID: UUID) async throws
    func fetchMySaves() async throws -> [Save]
}

struct SavesService: SavesServing {
    private let client: SupabaseClient

    init(client: SupabaseClient) {
        self.client = client
    }

    func saveWork(musicWorkID: UUID) async throws -> Save {
        guard let userID = try await AuthService(client: client).currentUserId() else {
            throw AuthServiceError.signedOut
        }

        return try await client
            .from("saves")
            .insert(SaveInsertInput(userID: userID, musicWorkID: musicWorkID))
            .select()
            .single()
            .execute()
            .value
    }

    func removeSave(musicWorkID: UUID) async throws {
        guard let userID = try await AuthService(client: client).currentUserId() else {
            throw AuthServiceError.signedOut
        }

        _ = try await client
            .from("saves")
            .delete()
            .eq("user_id", value: userID.uuidString)
            .eq("music_work_id", value: musicWorkID.uuidString)
            .execute()
    }

    func fetchMySaves() async throws -> [Save] {
        guard let userID = try await AuthService(client: client).currentUserId() else { return [] }

        return try await client
            .from("saves")
            .select("*, music_works(*)")
            .eq("user_id", value: userID.uuidString)
            .order("created_at", ascending: false)
            .execute()
            .value
    }
}

private struct SaveInsertInput: Encodable {
    let userID: UUID
    let musicWorkID: UUID

    enum CodingKeys: String, CodingKey {
        case userID = "user_id"
        case musicWorkID = "music_work_id"
    }
}
