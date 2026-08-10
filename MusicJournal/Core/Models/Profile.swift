import Foundation

enum AccountVisibility: String, Codable, CaseIterable, Sendable {
    case `public`
    case `private`

    var title: String { rawValue.capitalized }
}

enum ContentVisibility: String, Codable, CaseIterable, Sendable {
    case `public`
    case friends
    case `private`

    var title: String { rawValue.capitalized }
}

struct Profile: Codable, Identifiable, Equatable, Sendable {
    let id: UUID
    let userID: UUID
    var username: String
    var displayName: String
    var avatarURL: URL?
    var bio: String?
    var accountVisibility: AccountVisibility
    var defaultRatingVisibility: ContentVisibility
    var showStats: Bool
    var showRecentActivity: Bool
    let createdAt: Date?
    let updatedAt: Date?

    enum CodingKeys: String, CodingKey {
        case id
        case userID = "user_id"
        case username
        case displayName = "display_name"
        case avatarURL = "avatar_url"
        case bio
        case accountVisibility = "account_visibility"
        case defaultRatingVisibility = "default_rating_visibility"
        case showStats = "show_stats"
        case showRecentActivity = "show_recent_activity"
        case createdAt = "created_at"
        case updatedAt = "updated_at"
    }
}

/// The deliberately limited identity data exposed by `profile_search_results`.
/// Do not add private profile fields here without changing the view's security contract.
struct ProfileSearchResult: Codable, Identifiable, Equatable, Sendable {
    let userID: UUID
    let username: String
    let displayName: String
    let avatarURL: URL?
    let accountVisibility: AccountVisibility

    var id: UUID { userID }

    enum CodingKeys: String, CodingKey {
        case userID = "user_id"
        case username
        case displayName = "display_name"
        case avatarURL = "avatar_url"
        case accountVisibility = "account_visibility"
    }
}

struct ProfileInput: Encodable, Sendable {
    let userID: UUID
    let username: String
    let displayName: String
    let bio: String?
    let accountVisibility: AccountVisibility

    enum CodingKeys: String, CodingKey {
        case userID = "user_id"
        case username
        case displayName = "display_name"
        case bio
        case accountVisibility = "account_visibility"
    }
}

struct ProfileUpdateInput: Encodable, Sendable {
    let username: String
    let displayName: String
    let bio: String?
    let accountVisibility: AccountVisibility
    let defaultRatingVisibility: ContentVisibility

    enum CodingKeys: String, CodingKey {
        case username
        case displayName = "display_name"
        case bio
        case accountVisibility = "account_visibility"
        case defaultRatingVisibility = "default_rating_visibility"
    }
}
