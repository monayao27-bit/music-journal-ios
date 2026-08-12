import SwiftUI

struct MJButton: View {
    enum Style { case filled, plain }

    let title: String
    var style: Style = .filled
    var action: () -> Void
    @AppStorage("accent_color") private var accentRaw = AccentColor.transformativeTeal.rawValue

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(MJTypography.button)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
        }
        .buttonStyle(.plain)
        .foregroundStyle(style == .filled ? Color.white : .primary)
        .background(style == .filled ? accentColor : Color.clear, in: Capsule())
        .overlay {
            if style == .plain {
                Capsule().stroke(.separator.opacity(0.7), lineWidth: 0.5)
            }
        }
        .accessibilityAddTraits(.isButton)
    }

    private var accentColor: Color {
        (AccentColor(rawValue: accentRaw) ?? .transformativeTeal).color
    }
}
