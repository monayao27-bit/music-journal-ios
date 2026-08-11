import Foundation

struct UITestSavesService: SavesServing {
    private let userID = UUID(uuidString: "aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa")!

    func saveWork(musicWorkID: UUID) async throws -> Save {
        Save(
            id: UUID(),
            userID: userID,
            musicWorkID: musicWorkID,
            createdAt: Date(),
            musicWork: nil
        )
    }

    func removeSave(musicWorkID: UUID) async throws { }

    func fetchMySaves() async throws -> [Save] { [] }
}
