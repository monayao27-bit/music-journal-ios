import SwiftUI

struct MJErrorView: View {
    let message: String
    var retry: (() async -> Void)?

    var body: some View {
        VStack(spacing: 14) {
            Image(systemName: "exclamationmark.circle")
                .font(.title2)
            Text(message).multilineTextAlignment(.center)
            if let retry {
                MJButton(title: "Try again", style: .plain) {
                    Task {
                        await retry()
                    }
                }
            }
        }
        .padding(24)
        .frame(maxWidth: .infinity)
        .foregroundStyle(.secondary)
    }
}
