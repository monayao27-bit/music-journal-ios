import Foundation

enum MusicWorkType: String, Codable, CaseIterable, Sendable {
    case album
    case ep
    case track
    case single

    var title: String {
        rawValue == "ep" ? "EP" : rawValue.capitalized
    }
}

struct MusicWork: Codable, Identifiable, Equatable, Sendable {
    let id: UUID
    var title: String
    var workType: MusicWorkType
    var primaryArtistID: UUID?
    var artistDisplayName: String
    var releaseDate: Date?
    var coverArtURL: URL?
    var externalIDs: [String: String]
    let createdAt: Date?
    let updatedAt: Date?

    enum CodingKeys: String, CodingKey {
        case id
        case title
        case workType = "work_type"
        case primaryArtistID = "primary_artist_id"
        case artistDisplayName = "artist_display_name"
        case releaseDate = "release_date"
        case coverArtURL = "cover_art_url"
        case externalIDs = "external_ids"
        case createdAt = "created_at"
        case updatedAt = "updated_at"
    }
}

struct MusicSearchResponse: Decodable, Sendable {
    let results: [MusicSearchResult]
}

struct MusicSearchResult: Codable, Identifiable, Equatable, Sendable {
    let source: String
    let externalID: String
    let title: String
    let artistDisplayName: String
    let workType: MusicWorkType
    let releaseDate: String?
    let coverArtURL: URL?

    var id: String { source + ":" + externalID }

    enum CodingKeys: String, CodingKey {
        case source
        case externalID = "external_id"
        case title
        case artistDisplayName = "artist_display_name"
        case workType = "work_type"
        case releaseDate = "release_date"
        case coverArtURL = "cover_art_url"
    }

    func musicWork(id: UUID) -> MusicWork {
        MusicWork(
            id: id,
            title: title,
            workType: workType,
            primaryArtistID: nil,
            artistDisplayName: artistDisplayName,
            releaseDate: parsedReleaseDate,
            coverArtURL: coverArtURL,
            externalIDs: [source: externalID],
            createdAt: nil,
            updatedAt: nil
        )
    }

    private var parsedReleaseDate: Date? {
        guard let releaseDate else { return nil }
        let parts = releaseDate.split(separator: "-").compactMap { Int($0) }
        guard let year = parts.first else { return nil }
        var components = DateComponents()
        components.calendar = Calendar(identifier: .gregorian)
        components.year = year
        components.month = parts.count > 1 ? parts[1] : 1
        components.day = parts.count > 2 ? parts[2] : 1
        return components.date
    }
}

struct MusicTrack: Codable, Identifiable, Equatable, Sendable {
    let id: UUID
    let title: String
    let trackNumber: Int?
    let durationMilliseconds: Int?
    let artistDisplayName: String

    enum CodingKeys: String, CodingKey {
        case id
        case title
        case trackNumber = "track_number"
        case durationMilliseconds = "duration_ms"
        case artistDisplayName = "artist_display_name"
    }
}

struct MusicWorkDetail: Equatable, Sendable {
    let musicWork: MusicWork
    let tracks: [MusicTrack]
}
