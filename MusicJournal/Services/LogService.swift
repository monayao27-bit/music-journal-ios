import Foundation
import Supabase

struct LogService {
    private let client: SupabaseClient

    init(client: SupabaseClient) {
        self.client = client
    }

    func createLog(_ input: LogInput) async throws -> Log {
        if let error = RatingLogValidation.validate(shortComment: input.shortComment ?? "") {
            throw error
        }
        guard let userID = try await AuthService(client: client).currentUserId() else {
            throw AuthServiceError.signedOut
        }

        return try await client
            .from("logs")
            .insert(LogInsertInput(userID: userID, input: input))
            .select()
            .single()
            .execute()
            .value
    }

    func fetchProfileLogs(username: String) async throws -> [Log] {
        guard let profile = try await ProfileService(client: client).fetchProfile(username: username) else {
            return []
        }
        return try await client
            .from("logs")
            .select("*, music_works(*)")
            .eq("user_id", value: profile.userID.uuidString)
            .order("created_at", ascending: false)
            .execute()
            .value
    }

    func fetchMusicWorkLogs(musicWorkID: UUID) async throws -> [Log] {
        try await client
            .from("logs")
            .select()
            .eq("music_work_id", value: musicWorkID.uuidString)
            .order("created_at", ascending: false)
            .execute()
            .value
    }
}

private struct LogInsertInput: Encodable {
    let userID: UUID
    let musicWorkID: UUID
    let releaseEditionID: UUID?
    let ratingID: UUID?
    let shortComment: String?
    let listenedAt: Date?
    let visibility: ContentVisibility

    init(userID: UUID, input: LogInput) {
        self.userID = userID
        musicWorkID = input.musicWorkID
        releaseEditionID = input.releaseEditionID
        ratingID = input.ratingID
        shortComment = input.shortComment
        listenedAt = input.listenedAt
        visibility = input.visibility
    }

    enum CodingKeys: String, CodingKey {
        case userID = "user_id"
        case musicWorkID = "music_work_id"
        case releaseEditionID = "release_edition_id"
        case ratingID = "rating_id"
        case shortComment = "short_comment"
        case listenedAt = "listened_at"
        case visibility
    }
}
