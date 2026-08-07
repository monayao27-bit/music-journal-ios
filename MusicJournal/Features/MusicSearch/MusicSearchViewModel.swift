import Foundation
import Observation

@MainActor
@Observable
final class MusicSearchViewModel {
    let service: (any MusicCatalogueServing)?
    private(set) var setupError: String?
    var query = ""
    private(set) var results: [MusicSearchResult] = []
    private(set) var isLoading = false
    private(set) var isImporting = false
    private(set) var errorMessage: String?
    var path: [UUID] = []

    init(service: (any MusicCatalogueServing)? = nil) {
        if let service {
            self.service = service
        } else {
            do {
                self.service = MusicCatalogueService(client: try SupabaseClientProvider.makeClient())
            } catch {
                self.service = nil
                setupError = error.localizedDescription
            }
        }
    }

    func search() async {
        let trimmedQuery = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedQuery.isEmpty else {
            results = []
            errorMessage = nil
            return
        }
        guard let service else {
            errorMessage = setupError ?? "Music search is unavailable."
            return
        }

        isLoading = true
        errorMessage = nil
        do {
            results = try await service.searchMusic(query: trimmedQuery)
        } catch {
            errorMessage = error.localizedDescription
        }
        isLoading = false
    }

    func select(_ result: MusicSearchResult) async {
        guard let service else {
            errorMessage = setupError ?? "Music import is unavailable."
            return
        }

        isImporting = true
        errorMessage = nil
        do {
            path.append(try await service.importMusic(result))
        } catch {
            errorMessage = error.localizedDescription
        }
        isImporting = false
    }
}
