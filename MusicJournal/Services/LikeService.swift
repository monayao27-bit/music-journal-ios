import Foundation
import Supabase

protocol LikeServing {
    func toggleLike(logID: UUID?, reviewID: UUID?) async throws -> (count: Int, isLikedByMe: Bool)
    func fetchLikeState(logID: UUID?, reviewID: UUID?) async throws -> (count: Int, isLikedByMe: Bool)
}

struct LikeService: LikeServing {
    private let client: SupabaseClient

    init(client: SupabaseClient) {
        self.client = client
    }

    func toggleLike(logID: UUID?, reviewID: UUID?) async throws -> (count: Int, isLikedByMe: Bool) {
        try validate(logID: logID, reviewID: reviewID)
        guard let currentUserID = try await AuthService(client: client).currentUserId() else {
            throw AuthServiceError.signedOut
        }

        let existingLike = try await currentUserLike(
            userID: currentUserID,
            logID: logID,
            reviewID: reviewID
        )
        if let existingLike {
            _ = try await client
                .from("likes")
                .delete()
                .eq("id", value: existingLike.id.uuidString)
                .execute()
        } else {
            _ = try await client
                .from("likes")
                .insert(LikeInsertInput(userID: currentUserID, logID: logID, reviewID: reviewID))
                .execute()
        }

        return try await fetchLikeState(logID: logID, reviewID: reviewID)
    }

    func fetchLikeState(logID: UUID?, reviewID: UUID?) async throws -> (count: Int, isLikedByMe: Bool) {
        try validate(logID: logID, reviewID: reviewID)
        let likes: [Like]
        if let logID {
            likes = try await client
                .from("likes")
                .select()
                .eq("log_id", value: logID.uuidString)
                .execute()
                .value
        } else if let reviewID {
            likes = try await client
                .from("likes")
                .select()
                .eq("review_id", value: reviewID.uuidString)
                .execute()
                .value
        } else {
            likes = []
        }
        let currentUserID = try await AuthService(client: client).currentUserId()
        return (likes.count, likes.contains { $0.userID == currentUserID })
    }

    private func currentUserLike(userID: UUID, logID: UUID?, reviewID: UUID?) async throws -> Like? {
        if let logID {
            return try await client
                .from("likes")
                .select()
                .eq("user_id", value: userID.uuidString)
                .eq("log_id", value: logID.uuidString)
                .maybeSingle()
                .execute()
                .value
        } else if let reviewID {
            return try await client
                .from("likes")
                .select()
                .eq("user_id", value: userID.uuidString)
                .eq("review_id", value: reviewID.uuidString)
                .maybeSingle()
                .execute()
                .value
        } else {
            return nil
        }
    }

    private func validate(logID: UUID?, reviewID: UUID?) throws {
        if let error = LikeValidation.validate(logID: logID, reviewID: reviewID) {
            throw error
        }
    }
}

private struct LikeInsertInput: Encodable {
    let userID: UUID
    let logID: UUID?
    let reviewID: UUID?

    enum CodingKeys: String, CodingKey {
        case userID = "user_id"
        case logID = "log_id"
        case reviewID = "review_id"
    }
}
