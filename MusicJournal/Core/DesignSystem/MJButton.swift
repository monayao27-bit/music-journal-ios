import SwiftUI

struct MJButton: View {
    enum Style { case filled, plain }

    let title: String
    var style: Style = .filled
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(MJTypography.button)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
        }
        .buttonStyle(.plain)
        .foregroundStyle(style == .filled ? Color(uiColor: .systemBackground) : .primary)
        .background(style == .filled ? Color.primary : Color.clear, in: Capsule())
        .overlay {
            if style == .plain {
                Capsule().stroke(.separator.opacity(0.7), lineWidth: 0.5)
            }
        }
        .accessibilityAddTraits(.isButton)
    }
}
