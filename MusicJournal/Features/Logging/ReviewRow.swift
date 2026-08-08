import SwiftUI

struct ReviewRow: View {
    let review: Review

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .firstTextBaseline) {
                Text(review.title)
                    .font(.system(.headline, design: .serif).weight(.medium))
                Spacer(minLength: 12)
                if review.visibility != .public {
                    Image(systemName: "lock.fill")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .accessibilityLabel("Private review")
                }
            }
            Text(review.body)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .lineLimit(3)
            if let date = review.publishedAt ?? review.createdAt {
                Text(date.formatted(date: .abbreviated, time: .omitted))
                    .font(.caption)
                    .foregroundStyle(.tertiary)
            }
            LikeButton(reviewID: review.id)
        }
        .padding(.vertical, 4)
    }
}
