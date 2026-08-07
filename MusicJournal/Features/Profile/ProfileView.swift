import SwiftUI

struct ProfileView: View {
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    MJAvatar(initials: "MJ", size: 84)
                    VStack(spacing: 4) {
                        Text("Your profile").font(.title2.weight(.medium))
                        Text("Profile details arrive in Stage 1.").foregroundStyle(.secondary)
                    }
                    MJCard {
                        MJEmptyState(
                            title: "Your music journal will appear here.",
                            message: "Logs and ratings are intentionally not part of Stage 0.",
                            systemImage: "book.closed"
                        )
                    }
                }
                .padding(20)
            }
            .navigationTitle("Profile")
            .toolbar {
                NavigationLink("Edit") { EditProfileView() }
            }
        }
    }
}
