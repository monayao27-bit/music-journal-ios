import Foundation
import Supabase

protocol RelationshipServing {
    func follow(userID: UUID) async throws -> Relationship
    func unfollow(userID: UUID) async throws
    func fetchFollowStatus(userID: UUID) async throws -> Relationship?
    func fetchPendingRequests() async throws -> [Relationship]
    func respondToRequest(relationshipID: UUID, accept: Bool) async throws
    func fetchRelationships(profileUserID: UUID, kind: ProfileRelationshipKind) async throws -> [ProfileSearchResult]
}

enum ProfileRelationshipKind: String, CaseIterable, Sendable {
    case following
    case followers

    var title: String { rawValue.capitalized }
}

struct RelationshipService: RelationshipServing {
    private let client: SupabaseClient

    init(client: SupabaseClient) {
        self.client = client
    }

    func follow(userID: UUID) async throws -> Relationship {
        guard let currentUserID = try await AuthService(client: client).currentUserId() else {
            throw AuthServiceError.signedOut
        }

        return try await client
            .from("relationships")
            .insert(RelationshipInsertInput(followerID: currentUserID, followeeID: userID))
            .select()
            .single()
            .execute()
            .value
    }

    func unfollow(userID: UUID) async throws {
        guard let currentUserID = try await AuthService(client: client).currentUserId() else {
            throw AuthServiceError.signedOut
        }

        _ = try await client
            .from("relationships")
            .delete()
            .eq("follower_id", value: currentUserID.uuidString)
            .eq("followee_id", value: userID.uuidString)
            .execute()
    }

    func fetchFollowStatus(userID: UUID) async throws -> Relationship? {
        guard let currentUserID = try await AuthService(client: client).currentUserId() else { return nil }

        return try await client
            .from("relationships")
            .select()
            .eq("follower_id", value: currentUserID.uuidString)
            .eq("followee_id", value: userID.uuidString)
            .maybeSingle()
            .execute()
            .value
    }

    func fetchPendingRequests() async throws -> [Relationship] {
        guard let currentUserID = try await AuthService(client: client).currentUserId() else { return [] }

        return try await client
            .from("relationships")
            .select()
            .eq("followee_id", value: currentUserID.uuidString)
            .eq("status", value: RelationshipStatus.pending.rawValue)
            .order("created_at", ascending: false)
            .execute()
            .value
    }

    func respondToRequest(relationshipID: UUID, accept: Bool) async throws {
        if accept {
            _ = try await client
                .from("relationships")
                .update(RelationshipStatusUpdate(status: .accepted))
                .eq("id", value: relationshipID.uuidString)
                .select()
                .single()
                .execute()
        } else {
            _ = try await client
                .from("relationships")
                .delete()
                .eq("id", value: relationshipID.uuidString)
                .execute()
        }
    }

    func fetchRelationships(
        profileUserID: UUID,
        kind: ProfileRelationshipKind
    ) async throws -> [ProfileSearchResult] {
        try await client
            .rpc(
                "profile_relationships",
                params: ["profile_user_id": profileUserID.uuidString, "relationship_kind": kind.rawValue]
            )
            .execute()
            .value
    }
}

private struct RelationshipInsertInput: Encodable {
    let followerID: UUID
    let followeeID: UUID

    enum CodingKeys: String, CodingKey {
        case followerID = "follower_id"
        case followeeID = "followee_id"
    }
}

private struct RelationshipStatusUpdate: Encodable {
    let status: RelationshipStatus
}
