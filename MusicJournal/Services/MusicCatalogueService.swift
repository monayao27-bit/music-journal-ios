import Foundation
import Supabase

protocol MusicCatalogueServing {
    func searchMusic(query: String) async throws -> [MusicSearchResult]
    func importMusic(_ result: MusicSearchResult) async throws -> UUID
    func fetchMusicWork(id: UUID) async throws -> MusicWorkDetail
}

struct MusicCatalogueService: MusicCatalogueServing {
    private let client: SupabaseClient

    init(client: SupabaseClient) {
        self.client = client
    }

    func searchMusic(query: String) async throws -> [MusicSearchResult] {
        let response: MusicSearchResponse = try await client.functions.invoke(
            "music-search",
            options: FunctionInvokeOptions(body: SearchRequest(query: query, limit: 20))
        )
        return response.results
    }

    func importMusic(_ result: MusicSearchResult) async throws -> UUID {
        let response: ImportResponse = try await client.functions.invoke(
            "music-import",
            options: FunctionInvokeOptions(body: ImportRequest(
                source: result.source,
                externalID: result.externalID,
                workType: result.workType
            ))
        )
        return response.musicWorkID
    }

    func fetchMusicWork(id: UUID) async throws -> MusicWorkDetail {
        let musicWork: MusicWork = try await client
            .from("music_works")
            .select()
            .eq("id", value: id.uuidString)
            .single()
            .execute()
            .value
        let tracks: [MusicTrack] = try await client
            .from("tracks")
            .select()
            .eq("music_work_id", value: id.uuidString)
            .order("track_number", ascending: true)
            .execute()
            .value
        return MusicWorkDetail(musicWork: musicWork, tracks: tracks)
    }
}

private struct SearchRequest: Encodable {
    let query: String
    let limit: Int
}

private struct ImportRequest: Encodable {
    let source: String
    let externalID: String
    let workType: MusicWorkType

    enum CodingKeys: String, CodingKey {
        case source
        case externalID = "external_id"
        case workType = "work_type"
    }
}

private struct ImportResponse: Decodable {
    let musicWorkID: UUID

    enum CodingKeys: String, CodingKey {
        case musicWorkID = "music_work_id"
    }
}
