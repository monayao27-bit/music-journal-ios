import Foundation

struct Save: Codable, Identifiable, Equatable, Sendable {
    let id: UUID
    let userID: UUID
    let musicWorkID: UUID
    let createdAt: Date?
    let musicWork: MusicWork?

    enum CodingKeys: String, CodingKey {
        case id
        case userID = "user_id"
        case musicWorkID = "music_work_id"
        case createdAt = "created_at"
        case musicWork = "music_works"
    }
}
