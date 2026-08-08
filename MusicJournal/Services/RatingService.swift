import Foundation
import Supabase

struct RatingService {
    private let client: SupabaseClient

    init(client: SupabaseClient) {
        self.client = client
    }

    func upsertRating(
        musicWorkID: UUID,
        value: Double?,
        visibility: ContentVisibility,
    ) async throws -> Rating {
        if let error = RatingLogValidation.validate(rating: value) {
            throw error
        }
        guard let userID = try await AuthService(client: client).currentUserId() else {
            throw AuthServiceError.signedOut
        }

        let request = try client
            .from("ratings")
            .upsert(
                RatingUpsertInput(
                    userID: userID,
                    musicWorkID: musicWorkID,
                    value: value,
                    visibility: visibility
                ),
                onConflict: "user_id,music_work_id"
            )

        return try await request
            .select()
            .single()
            .execute()
            .value
    }

    func fetchMyRating(musicWorkID: UUID) async throws -> Rating? {
        guard let userID = try await AuthService(client: client).currentUserId() else { return nil }
        return try await client
            .from("ratings")
            .select()
            .eq("user_id", value: userID.uuidString)
            .eq("music_work_id", value: musicWorkID.uuidString)
            .maybeSingle()
            .execute()
            .value
    }
}

private struct RatingUpsertInput: Encodable {
    let userID: UUID
    let musicWorkID: UUID
    let value: Double?
    let visibility: ContentVisibility

    enum CodingKeys: String, CodingKey {
        case userID = "user_id"
        case musicWorkID = "music_work_id"
        case value
        case visibility
    }
}
