import SwiftUI

struct EditProfileView: View {
    var body: some View {
        VStack(spacing: 18) {
            MJEmptyState(
                title: "Profile editing is next",
                message: "This route is in place; editable profile data is a Stage 1 feature.",
                systemImage: "pencil"
            )
        }
        .padding(20)
        .navigationTitle("Edit profile")
        .navigationBarTitleDisplayMode(.inline)
    }
}
