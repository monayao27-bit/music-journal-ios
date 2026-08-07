import SwiftUI

struct MJAvatar: View {
    var initials: String = "MJ"
    var size: CGFloat = 64

    var body: some View {
        Text(initials)
            .font(.system(size: size * 0.32, weight: .medium, design: .serif))
            .frame(width: size, height: size)
            .background(.quaternary, in: Circle())
            .accessibilityLabel("Profile avatar")
    }
}
