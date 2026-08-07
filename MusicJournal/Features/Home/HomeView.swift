import SwiftUI

struct HomeView: View {
    let sessionManager: AuthSessionManager

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    Text("Music Journal")
                        .font(.system(size: 38, weight: .medium, design: .serif))
                    Text("A personal record of what you listen to.")
                        .foregroundStyle(.secondary)
                    MJCard {
                        MJEmptyState(
                            title: "Your home is waiting",
                            message: "Profile complete. Your future listening activity will live here.",
                            systemImage: "waveform"
                        )
                    }
                }
                .padding(20)
            }
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}
