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

enum AccentColor: String, Codable, CaseIterable, Sendable {
    case dustyRose = "dusty_rose"
    case clay
    case transformativeTeal = "transformative_teal"
    case freshPurple = "fresh_purple"
    case sage
    case cocoaPowder = "cocoa_powder"

    var title: String {
        switch self {
        case .dustyRose: "Dusty rose"
        case .clay: "Clay"
        case .transformativeTeal: "Transformative teal"
        case .freshPurple: "Fresh purple"
        case .sage: "Sage"
        case .cocoaPowder: "Cocoa powder"
        }
    }

    /// Chosen for at least 4.5:1 contrast with white text and to remain distinct on both system surfaces.
    var hex: String {
        switch self {
        case .dustyRose: "#9D5263"
        case .clay: "#925137"
        case .transformativeTeal: "#00766F"
        case .freshPurple: "#6656BB"
        case .sage: "#4E7458"
        case .cocoaPowder: "#694637"
        }
    }
}

struct Profile: Codable, Identifiable, Equatable, Sendable {
    let id: UUID
    let userID: UUID
    var username: String
    var displayName: String
    var avatarURL: URL?
    var coverImageURL: URL?
    var bio: String?
    var accountVisibility: AccountVisibility
    var defaultRatingVisibility: ContentVisibility
    var showStats: Bool
    var showRecentActivity: Bool
    var accentColor: AccentColor
    let createdAt: Date?
    let updatedAt: Date?

    enum CodingKeys: String, CodingKey {
        case id
        case userID = "user_id"
        case username
        case displayName = "display_name"
        case avatarURL = "avatar_url"
        case coverImageURL = "cover_image_url"
        case bio
        case accountVisibility = "account_visibility"
        case defaultRatingVisibility = "default_rating_visibility"
        case showStats = "show_stats"
        case showRecentActivity = "show_recent_activity"
        case accentColor = "accent_color"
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
    let avatarURL: URL?
    let coverImageURL: URL?
    let accentColor: AccentColor

    enum CodingKeys: String, CodingKey {
        case username
        case displayName = "display_name"
        case bio
        case accountVisibility = "account_visibility"
        case defaultRatingVisibility = "default_rating_visibility"
        case avatarURL = "avatar_url"
        case coverImageURL = "cover_image_url"
        case accentColor = "accent_color"
    }

}

extension ProfileUpdateInput {
    init(profile: Profile, accentColor: AccentColor? = nil) {
        username = profile.username
        displayName = profile.displayName
        bio = profile.bio
        accountVisibility = profile.accountVisibility
        defaultRatingVisibility = profile.defaultRatingVisibility
        avatarURL = profile.avatarURL
        coverImageURL = profile.coverImageURL
        self.accentColor = accentColor ?? profile.accentColor
    }
}
