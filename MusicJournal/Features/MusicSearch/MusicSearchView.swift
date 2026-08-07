import SwiftUI

struct MusicSearchView: View {
    var body: some View {
        NavigationStack {
            MJEmptyState(
                title: "Find music later",
                message: "Music search is planned for Stage 2. This placeholder keeps the app’s navigation ready.",
                systemImage: "magnifyingglass"
            )
            .navigationTitle("Search")
        }
    }
}
