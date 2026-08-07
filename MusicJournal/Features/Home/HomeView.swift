import SwiftUI

struct HomeView: View {
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    Text("Music Journal")
                        .font(.system(size: 38, weight: .medium, design: .serif))
                    Text("A personal record of what you listen to.")
                        .font(.body)
                        .foregroundStyle(.secondary)
                    MJCard {
                        MJEmptyState(
                            title: "Your listening story starts here",
                            message: "The home feed arrives after the foundations are in place.",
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
