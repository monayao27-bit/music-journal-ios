import Foundation

struct UITestRelationshipService: RelationshipServing {
    private let currentUserID = UUID(uuidString: "66666666-6666-6666-6666-666666666666")!

    func follow(userID: UUID) async throws -> Relationship {
        Relationship(
            id: UUID(),
            followerID: currentUserID,
            followeeID: userID,
            status: .accepted,
            createdAt: Date(),
            updatedAt: Date()
        )
    }

    func unfollow(userID: UUID) async throws { }
    func fetchFollowStatus(userID: UUID) async throws -> Relationship? { nil }
    func fetchPendingRequests() async throws -> [Relationship] { [] }
    func respondToRequest(relationshipID: UUID, accept: Bool) async throws { }
    func fetchRelationships(profileUserID: UUID, kind: ProfileRelationshipKind) async throws -> [ProfileSearchResult] {
        [ProfileSearchResult(
            userID: UUID(uuidString: "bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb")!,
            username: "testlistener",
            displayName: "Test Listener",
            avatarURL: nil,
            accountVisibility: .public
        )]
    }
}

struct UITestFeedService: FeedServing {
    func fetchFeed() async throws -> [FeedItem] {
        let log = Log(
            id: UUID(uuidString: "77777777-7777-7777-7777-777777777777")!,
            userID: UUID(uuidString: "88888888-8888-8888-8888-888888888888")!,
            musicWorkID: UUID(uuidString: "99999999-9999-9999-9999-999999999999")!,
            releaseEditionID: nil,
            ratingID: nil,
            shortComment: "A small moment from someone you follow.",
            listenedAt: nil,
            visibility: .public,
            status: .published,
            createdAt: Date(),
            updatedAt: Date()
        )
        return [.log(log)]
    }
}

struct UITestProfileSearchService: ProfileSearching {
    let accountVisibility: AccountVisibility

    init(accountVisibility: AccountVisibility = .public) {
        self.accountVisibility = accountVisibility
    }

    func searchProfiles(usernamePrefix: String) async throws -> [ProfileSearchResult] {
        [ProfileSearchResult(
            userID: UUID(uuidString: "bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb")!,
            username: "testlistener",
            displayName: "Test Listener",
            avatarURL: nil,
            accountVisibility: accountVisibility,
        )]
    }
}

struct UITestPrivateRelationshipService: RelationshipServing {
    private let currentUserID = UUID(uuidString: "66666666-6666-6666-6666-666666666666")!

    func follow(userID: UUID) async throws -> Relationship {
        Relationship(
            id: UUID(),
            followerID: currentUserID,
            followeeID: userID,
            status: .pending,
            createdAt: Date(),
            updatedAt: Date()
        )
    }

    func unfollow(userID: UUID) async throws { }
    func fetchFollowStatus(userID: UUID) async throws -> Relationship? { nil }
    func fetchPendingRequests() async throws -> [Relationship] { [] }
    func respondToRequest(relationshipID: UUID, accept: Bool) async throws { }
    func fetchRelationships(profileUserID: UUID, kind: ProfileRelationshipKind) async throws -> [ProfileSearchResult] { [] }
}
