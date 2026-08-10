import SwiftUI

struct FeedItemRow: View {
    let item: FeedItem
    let sessionManager: AuthSessionManager

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("From someone you follow")
                .font(.caption.weight(.medium))
                .foregroundStyle(.tertiary)
            AuthorProfileLink(userID: item.userID, sessionManager: sessionManager)
            switch item {
            case let .log(log):
                LogRow(log: log)
            case let .review(review):
                ReviewRow(review: review)
            }
        }
        .padding(.vertical, 8)
    }
}
