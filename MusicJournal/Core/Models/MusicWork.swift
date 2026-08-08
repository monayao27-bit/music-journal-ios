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

    init(
        id: UUID,
        title: String,
        workType: MusicWorkType,
        primaryArtistID: UUID?,
        artistDisplayName: String,
        releaseDate: Date?,
        coverArtURL: URL?,
        externalIDs: [String: String],
        createdAt: Date?,
        updatedAt: Date?
    ) {
        self.id = id
        self.title = title
        self.workType = workType
        self.primaryArtistID = primaryArtistID
        self.artistDisplayName = artistDisplayName
        self.releaseDate = releaseDate
        self.coverArtURL = coverArtURL
        self.externalIDs = externalIDs
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(UUID.self, forKey: .id)
        title = try container.decode(String.self, forKey: .title)
        workType = try container.decode(MusicWorkType.self, forKey: .workType)
        primaryArtistID = try container.decodeIfPresent(UUID.self, forKey: .primaryArtistID)
        artistDisplayName = try container.decode(String.self, forKey: .artistDisplayName)
        releaseDate = MusicReleaseDateParser.parse(
            try container.decodeIfPresent(String.self, forKey: .releaseDate)
        )
        coverArtURL = try container.decodeIfPresent(URL.self, forKey: .coverArtURL)
        externalIDs = try container.decode([String: String].self, forKey: .externalIDs)
        createdAt = try container.decodeIfPresent(Date.self, forKey: .createdAt)
        updatedAt = try container.decodeIfPresent(Date.self, forKey: .updatedAt)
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
        MusicReleaseDateParser.parse(releaseDate)
    }
}

private enum MusicReleaseDateParser {
    static func parse(_ releaseDate: String?) -> Date? {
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
