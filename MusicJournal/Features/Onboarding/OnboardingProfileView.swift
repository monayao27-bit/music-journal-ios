import SwiftUI

struct OnboardingProfileView: View {
    var body: some View {
        VStack(spacing: 18) {
            Text("Make it yours").font(.largeTitle.weight(.medium))
            Text("Profile setup is the next stage of the journal.")
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
            MJButton(title: "Continue", style: .plain) { }
        }
        .padding(24)
    }
}
