import SwiftUI

struct LogRow: View {
    let log: Log

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                if let date = log.listenedAt ?? log.createdAt {
                    Text(date.formatted(date: .abbreviated, time: .omitted))
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                if log.visibility != .public {
                    Image(systemName: "lock.fill")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .accessibilityLabel("Private log")
                }
            }
            if let shortComment = log.shortComment, !shortComment.isEmpty {
                Text(shortComment)
                    .font(MJTypography.personalVoice)
            } else {
                Text("Logged a listen")
                    .foregroundStyle(.secondary)
            }
            LikeButton(logID: log.id)
        }
        .padding(.vertical, 4)
    }
}
