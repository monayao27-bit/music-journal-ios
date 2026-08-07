import Foundation

struct UITestMusicCatalogueService: MusicCatalogueServing {
    let hasSearchResult: Bool

    private let workID = UUID(uuidString: "11111111-1111-1111-1111-111111111111")!
    private let result = MusicSearchResult(
        source: "spotify",
        externalID: "test-album",
        title: "Test Album",
        artistDisplayName: "Test Artist",
        workType: .album,
        releaseDate: "2024-01-01",
        coverArtURL: nil
    )

    func searchMusic(query: String) async throws -> [MusicSearchResult] {
        hasSearchResult ? [result] : []
    }

    func importMusic(_ result: MusicSearchResult) async throws -> UUID {
        workID
    }

    func fetchMusicWork(id: UUID) async throws -> MusicWorkDetail {
        MusicWorkDetail(
            musicWork: result.musicWork(id: id),
            tracks: [
                MusicTrack(
                    id: UUID(uuidString: "22222222-2222-2222-2222-222222222222")!,
                    title: "Test Track",
                    trackNumber: 1,
                    durationMilliseconds: 180_000,
                    artistDisplayName: "Test Artist"
                ),
            ]
        )
    }
}
