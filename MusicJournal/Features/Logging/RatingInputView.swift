import Foundation
import SwiftUI

struct RatingInputView: View {
    @Binding var value: Double?

    private var accessibilityValue: String {
        guard let value else { return "No rating" }
        return String(format: "%.1f stars", value)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 2) {
                ForEach(1...10, id: \.self) { index in
                    let rating = Double(index) / 2
                    Button {
                        value = rating
                    } label: {
                        Image(systemName: symbol(for: rating))
                            .font(.title3)
                            .foregroundStyle((value ?? 0) >= rating ? .primary : .tertiary)
                            .frame(width: 25, height: 32)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(String(format: "%.1f stars", rating))
                    .accessibilityHint("Set rating")
                }
                if value != nil {
                    Button("Clear") { value = nil }
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .accessibilityLabel("Clear rating")
                }
            }
            Text(accessibilityValue)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .accessibilityElement(children: .contain)
        .accessibilityLabel("Rating")
        .accessibilityValue(accessibilityValue)
        .accessibilityIdentifier("rating-input")
    }

    private func symbol(for rating: Double) -> String {
        if rating.rounded() == rating { return "star.fill" }
        return "star.leadinghalf.filled"
    }
}
