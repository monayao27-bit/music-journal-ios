import Foundation

enum ReviewStatus: String, Codable, CaseIterable, Sendable {
    case draft
    case published
}

struct Review: Codable, Identifiable, Equatable, Sendable {
    let id: UUID
    let userID: UUID
    let musicWorkID: UUID
    let releaseEditionID: UUID?
    let ratingID: UUID?
    var title: String
    var body: String
    var visibility: ContentVisibility
    var status: ReviewStatus
    let createdAt: Date?
    let updatedAt: Date?
    let publishedAt: Date?

    enum CodingKeys: String, CodingKey {
        case id
        case userID = "user_id"
        case musicWorkID = "music_work_id"
        case releaseEditionID = "release_edition_id"
        case ratingID = "rating_id"
        case title
        case body
        case visibility
        case status
        case createdAt = "created_at"
        case updatedAt = "updated_at"
        case publishedAt = "published_at"
    }
}

struct ReviewInput: Encodable, Sendable {
    let musicWorkID: UUID
    let releaseEditionID: UUID?
    let ratingID: UUID?
    let title: String
    let body: String
    let visibility: ContentVisibility
    let status: ReviewStatus

    enum CodingKeys: String, CodingKey {
        case musicWorkID = "music_work_id"
        case releaseEditionID = "release_edition_id"
        case ratingID = "rating_id"
        case title
        case body
        case visibility
        case status
    }
}

struct ReviewUpdateInput: Encodable, Sendable {
    let id: UUID
    let title: String
    let body: String
    let visibility: ContentVisibility
    let status: ReviewStatus

    enum CodingKeys: String, CodingKey {
        case id
        case title
        case body
        case visibility
        case status
    }
}
