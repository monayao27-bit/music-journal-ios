import SwiftUI

struct HomeView: View {
    let sessionManager: AuthSessionManager
    let feedService: (any FeedServing)?
    @State private var items: [FeedItem] = []
    @State private var errorMessage: String?
    @State private var isLoading = true

    init(sessionManager: AuthSessionManager, feedService: (any FeedServing)? = nil) {
        self.sessionManager = sessionManager
        if let feedService {
            self.feedService = feedService
        } else {
            do {
                self.feedService = FeedService(client: try SupabaseClientProvider.makeClient())
            } catch {
                self.feedService = nil
            }
        }
    }

    var body: some View {
        NavigationStack {
            Group {
                if isLoading {
                    MJLoadingView(message: "Gathering your feed…")
                } else if let errorMessage {
                    MJErrorView(message: errorMessage, retry: { Task { @MainActor in await loadFeed() } })
                } else if items.isEmpty {
                    MJEmptyState(
                        title: "Follow a few voices",
                        message: "Follow people whose listening you want to keep up with. Their public and shared-with-you activity will appear here.",
                        systemImage: "person.2"
                    )
                } else {
                    ScrollView {
                        LazyVStack(alignment: .leading, spacing: 0) {
                            ForEach(items) { item in
                                FeedItemRow(item: item, sessionManager: sessionManager)
                                Divider()
                            }
                        }
                        .padding(.horizontal, 20)
                    }
                }
            }
            .navigationTitle("Home")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                NavigationLink("People") {
                    ProfileSearchView(sessionManager: sessionManager)
                }
            }
            .refreshable { await loadFeed() }
            .task { await loadFeed() }
        }
    }

    private func loadFeed() async {
        guard let feedService else {
            errorMessage = "Your feed is unavailable. Check your Supabase configuration."
            isLoading = false
            return
        }
        isLoading = true
        errorMessage = nil
        do {
            items = try await feedService.fetchFeed()
        } catch {
            errorMessage = error.localizedDescription
        }
        isLoading = false
    }
}
