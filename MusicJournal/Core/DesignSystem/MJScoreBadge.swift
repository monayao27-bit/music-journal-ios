import SwiftUI

struct MJScoreBadge: View {
    let score: Double
    var label: String? = nil

    var body: some View {
        Text(text)
            .font(.caption2.weight(.bold))
            .monospacedDigit()
            .foregroundStyle(Color.accentColor)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(Color.accentColor.opacity(0.12), in: RoundedRectangle(cornerRadius: 7, style: .continuous))
            .accessibilityLabel(label.map { "\($0) rating" } ?? "Rating")
            .accessibilityValue("\(String(format: "%.1f", score)) out of 5 stars")
    }

    private var text: String {
        let value = String(format: "%.1f", score)
        return label.map { "\($0) \(value)" } ?? value
    }
}
