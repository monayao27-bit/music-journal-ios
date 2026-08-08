import Foundation
import Supabase

protocol ReviewServing {
    func createReview(_ input: ReviewInput) async throws -> Review
    func updateReview(_ input: ReviewUpdateInput) async throws -> Review
    func fetchReview(id: UUID) async throws -> Review?
    func fetchProfileReviews(username: String) async throws -> [Review]
    func fetchMusicWorkReviews(musicWorkID: UUID) async throws -> [Review]
}

struct ReviewService: ReviewServing {
    private let client: SupabaseClient

    init(client: SupabaseClient) {
        self.client = client
    }

    func createReview(_ input: ReviewInput) async throws -> Review {
        try validate(title: input.title, body: input.body)
        guard let userID = try await AuthService(client: client).currentUserId() else {
            throw AuthServiceError.signedOut
        }

        return try await client
            .from("reviews")
            .insert(ReviewInsertInput(userID: userID, input: input))
            .select()
            .single()
            .execute()
            .value
    }

    func updateReview(_ input: ReviewUpdateInput) async throws -> Review {
        try validate(title: input.title, body: input.body)
        guard let userID = try await AuthService(client: client).currentUserId() else {
            throw AuthServiceError.signedOut
        }

        return try await client
            .from("reviews")
            .update(ReviewUpdatePayload(input: input))
            .eq("id", value: input.id.uuidString)
            .eq("user_id", value: userID.uuidString)
            .select()
            .single()
            .execute()
            .value
    }

    func fetchReview(id: UUID) async throws -> Review? {
        try await client
            .from("reviews")
            .select()
            .eq("id", value: id.uuidString)
            .maybeSingle()
            .execute()
            .value
    }

    func fetchProfileReviews(username: String) async throws -> [Review] {
        guard let profile = try await ProfileService(client: client).fetchProfile(username: username) else {
            return []
        }
        return try await client
            .from("reviews")
            .select()
            .eq("user_id", value: profile.userID.uuidString)
            .order("published_at", ascending: false)
            .execute()
            .value
    }

    func fetchMusicWorkReviews(musicWorkID: UUID) async throws -> [Review] {
        try await client
            .from("reviews")
            .select()
            .eq("music_work_id", value: musicWorkID.uuidString)
            .order("published_at", ascending: false)
            .execute()
            .value
    }

    private func validate(title: String, body: String) throws {
        if let error = ReviewValidation.validate(title: title) ?? ReviewValidation.validate(body: body) {
            throw error
        }
    }
}

private struct ReviewInsertInput: Encodable {
    let userID: UUID
    let musicWorkID: UUID
    let releaseEditionID: UUID?
    let ratingID: UUID?
    let title: String
    let body: String
    let visibility: ContentVisibility
    let status: ReviewStatus

    init(userID: UUID, input: ReviewInput) {
        self.userID = userID
        musicWorkID = input.musicWorkID
        releaseEditionID = input.releaseEditionID
        ratingID = input.ratingID
        title = input.title
        body = input.body
        visibility = input.visibility
        status = input.status
    }

    enum CodingKeys: String, CodingKey {
        case userID = "user_id"
        case musicWorkID = "music_work_id"
        case releaseEditionID = "release_edition_id"
        case ratingID = "rating_id"
        case title
        case body
        case visibility
        case status
    }
}

private struct ReviewUpdatePayload: Encodable {
    let title: String
    let body: String
    let visibility: ContentVisibility
    let status: ReviewStatus

    init(input: ReviewUpdateInput) {
        title = input.title
        body = input.body
        visibility = input.visibility
        status = input.status
    }
}
