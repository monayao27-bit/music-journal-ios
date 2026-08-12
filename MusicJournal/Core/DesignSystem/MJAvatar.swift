import SwiftUI

struct MJAvatar: View {
    var initials: String = "SC"
    var size: CGFloat = 64
    var imageURL: URL? = nil

    var body: some View {
        Group {
            if let imageURL {
                AsyncImage(url: imageURL) { image in
                    image.resizable().scaledToFill()
                } placeholder: {
                    fallback
                }
            } else {
                fallback
            }
        }
        .frame(width: size, height: size)
        .clipShape(Circle())
        .overlay(Circle().stroke(.background, lineWidth: 3))
            .accessibilityLabel("Profile avatar")
    }

    private var fallback: some View {
        Text(initials)
            .font(.system(size: size * 0.32, weight: .medium, design: .serif))
            .frame(width: size, height: size)
            .background(.quaternary, in: Circle())
    }
}
