import Foundation
import Supabase

protocol FeedServing {
    func fetchFeed() async throws -> [FeedItem]
}

struct FeedService: FeedServing {
    private let client: SupabaseClient

    init(client: SupabaseClient) {
        self.client = client
    }

    func fetchFeed() async throws -> [FeedItem] {
        guard let currentUserID = try await AuthService(client: client).currentUserId() else {
            throw AuthServiceError.signedOut
        }
        let relationships: [Relationship] = try await client
            .from("relationships")
            .select()
            .eq("follower_id", value: currentUserID.uuidString)
            .eq("status", value: RelationshipStatus.accepted.rawValue)
            .execute()
            .value
        let followeeIDs = relationships.map { $0.followeeID.uuidString }
        guard !followeeIDs.isEmpty else { return [] }

        // These requests only scope to followed users. RLS determines which rows remain visible.
        let logs: [Log] = try await client
            .from("logs")
            .select()
            .in("user_id", values: followeeIDs)
            .order("created_at", ascending: false)
            .execute()
            .value
        let reviews: [Review] = try await client
            .from("reviews")
            .select()
            .in("user_id", values: followeeIDs)
            .order("published_at", ascending: false)
            .execute()
            .value

        return (logs.map(FeedItem.log) + reviews.map(FeedItem.review))
            .sorted { ($0.createdAt ?? .distantPast) > ($1.createdAt ?? .distantPast) }
    }
}
