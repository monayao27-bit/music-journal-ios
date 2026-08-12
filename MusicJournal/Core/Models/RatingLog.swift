import Foundation

enum LogStatus: String, Codable, CaseIterable, Sendable {
    case draft
    case published
}

struct Rating: Codable, Identifiable, Equatable, Sendable {
    let id: UUID
    let userID: UUID
    let musicWorkID: UUID
    let releaseEditionID: UUID?
    var value: Double?
    var visibility: ContentVisibility
    let createdAt: Date?
    let updatedAt: Date?

    enum CodingKeys: String, CodingKey {
        case id
        case userID = "user_id"
        case musicWorkID = "music_work_id"
        case releaseEditionID = "release_edition_id"
        case value
        case visibility
        case createdAt = "created_at"
        case updatedAt = "updated_at"
    }
}

struct Log: Codable, Identifiable, Equatable, Sendable {
    let id: UUID
    let userID: UUID
    let musicWorkID: UUID
    let releaseEditionID: UUID?
    let ratingID: UUID?
    var shortComment: String?
    var listenedAt: Date?
    var visibility: ContentVisibility
    var status: LogStatus
    let createdAt: Date?
    let updatedAt: Date?
    var musicWork: MusicWork? = nil

    enum CodingKeys: String, CodingKey {
        case id
        case userID = "user_id"
        case musicWorkID = "music_work_id"
        case releaseEditionID = "release_edition_id"
        case ratingID = "rating_id"
        case shortComment = "short_comment"
        case listenedAt = "listened_at"
        case visibility
        case status
        case createdAt = "created_at"
        case updatedAt = "updated_at"
        case musicWork = "music_works"
    }
}

struct LogInput: Encodable, Sendable {
    let musicWorkID: UUID
    let releaseEditionID: UUID?
    let ratingID: UUID?
    let shortComment: String?
    let listenedAt: Date?
    let visibility: ContentVisibility

    enum CodingKeys: String, CodingKey {
        case musicWorkID = "music_work_id"
        case releaseEditionID = "release_edition_id"
        case ratingID = "rating_id"
        case shortComment = "short_comment"
        case listenedAt = "listened_at"
        case visibility
    }
}
