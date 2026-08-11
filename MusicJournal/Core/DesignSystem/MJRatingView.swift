import SwiftUI

struct MJRatingView: View {
    @Binding var value: Double?

    private var accessibilityDescription: String {
        guard let value else { return "Rating: no rating selected" }
        return "Rating: \(String(format: "%.1f", value)) out of 5 stars"
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 5) {
                ForEach(1...5, id: \.self) { star in
                    ZStack {
                        Image(systemName: symbol(for: star))
                            .font(.title3)
                            .foregroundStyle((value ?? 0) >= Double(star) - 0.5 ? .primary : .tertiary)
                        HStack(spacing: 0) {
                            selectionButton(for: Double(star) - 0.5)
                            selectionButton(for: Double(star))
                        }
                    }
                    .frame(width: 30, height: 32)
                }
                if value != nil {
                    Button("Clear") { value = nil }
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .accessibilityHidden(true)
                }
            }
            Text(visibleValue)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .contentShape(Rectangle())
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(accessibilityDescription)
        .accessibilityHint("Swipe up or down to adjust in half-star steps")
        .accessibilityAdjustableAction(adjustRating)
    }

    @ViewBuilder
    private func selectionButton(for rating: Double) -> some View {
        Button { value = rating } label: {
            Color.clear
        }
        .buttonStyle(.plain)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .accessibilityHidden(true)
    }

    private var visibleValue: String {
        guard let value else { return "No rating" }
        return "\(String(format: "%.1f", value)) / 5"
    }

    private func symbol(for star: Int) -> String {
        let lowerBound = Double(star) - 0.5
        if (value ?? 0) >= Double(star) { return "star.fill" }
        if (value ?? 0) >= lowerBound { return "star.leadinghalf.filled" }
        return "star"
    }

    private func adjustRating(_ direction: AccessibilityAdjustmentDirection) {
        switch direction {
        case .increment:
            value = min((value ?? 0) + 0.5, 5)
        case .decrement:
            guard let value else { return }
            self.value = value <= 0.5 ? nil : value - 0.5
        @unknown default:
            break
        }
    }
}
