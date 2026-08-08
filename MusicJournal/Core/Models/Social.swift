import Foundation

enum RelationshipStatus: String, Codable, CaseIterable, Sendable {
    case pending
    case accepted
}

struct Relationship: Codable, Identifiable, Equatable, Sendable {
    let id: UUID
    let followerID: UUID
    let followeeID: UUID
    var status: RelationshipStatus
    let createdAt: Date?
    let updatedAt: Date?

    enum CodingKeys: String, CodingKey {
        case id
        case followerID = "follower_id"
        case followeeID = "followee_id"
        case status
        case createdAt = "created_at"
        case updatedAt = "updated_at"
    }
}

struct Like: Codable, Identifiable, Equatable, Sendable {
    let id: UUID
    let userID: UUID
    let logID: UUID?
    let reviewID: UUID?
    let createdAt: Date?

    enum CodingKeys: String, CodingKey {
        case id
        case userID = "user_id"
        case logID = "log_id"
        case reviewID = "review_id"
        case createdAt = "created_at"
    }
}

enum FeedItem: Identifiable, Equatable, Sendable {
    case log(Log)
    case review(Review)

    var id: UUID {
        switch self {
        case let .log(log): log.id
        case let .review(review): review.id
        }
    }

    var userID: UUID {
        switch self {
        case let .log(log): log.userID
        case let .review(review): review.userID
        }
    }

    var createdAt: Date? {
        switch self {
        case let .log(log): log.createdAt
        case let .review(review): review.publishedAt ?? review.createdAt
        }
    }
}
