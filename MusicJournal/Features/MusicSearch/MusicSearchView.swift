import SwiftUI

struct MusicSearchView: View {
    let sessionManager: AuthSessionManager?
    @State private var viewModel: MusicSearchViewModel

    init(
        sessionManager: AuthSessionManager? = nil,
        service: (any MusicCatalogueServing)? = nil
    ) {
        self.sessionManager = sessionManager
        _viewModel = State(initialValue: MusicSearchViewModel(service: service))
    }

    var body: some View {
        @Bindable var viewModel = viewModel
        NavigationStack(path: $viewModel.path) {
            Group {
                if viewModel.isLoading {
                    MJLoadingView(message: "Searching music…")
                } else if let errorMessage = viewModel.errorMessage {
                    MJErrorView(message: errorMessage) {
                        Task { await viewModel.search() }
                    }
                } else if viewModel.results.isEmpty {
                    MJEmptyState(
                        title: "Find something to remember",
                        message: "Search for an album, EP, track, or single.",
                        systemImage: "magnifyingglass"
                    )
                } else {
                    List(viewModel.results) { result in
                        Button {
                            Task { await viewModel.select(result) }
                        } label: {
                            MusicSearchResultRow(result: result)
                        }
                        .buttonStyle(.plain)
                        .accessibilityIdentifier("music-search-result")
                    }
                    .listStyle(.plain)
                    .overlay {
                        if viewModel.isImporting {
                            ProgressView("Opening music…")
                                .padding()
                                .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 12))
                        }
                    }
                }
            }
            .navigationTitle("Search")
            .searchable(text: $viewModel.query, prompt: "Album, track, or artist")
            .onSubmit(of: .search) {
                Task { await viewModel.search() }
            }
            .toolbar {
                Button("Search") { Task { await viewModel.search() } }
                    .disabled(viewModel.query.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            }
            .navigationDestination(for: UUID.self) { id in
                MusicDetailView(
                    musicWorkID: id,
                    service: viewModel.service,
                    sessionManager: sessionManager
                )
            }
        }
    }
}
