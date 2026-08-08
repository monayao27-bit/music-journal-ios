import SwiftUI

struct LikeButton: View {
    let logID: UUID?
    let reviewID: UUID?
    let service: (any LikeServing)?

    @State private var count = 0
    @State private var isLikedByMe = false
    @State private var isLoading = false

    init(logID: UUID? = nil, reviewID: UUID? = nil, service: (any LikeServing)? = nil) {
        self.logID = logID
        self.reviewID = reviewID
        if let service {
            self.service = service
        } else {
            do {
                self.service = LikeService(client: try SupabaseClientProvider.makeClient())
            } catch {
                self.service = nil
            }
        }
    }

    var body: some View {
        Button { toggle() } label: {
            HStack(spacing: 5) {
                Image(systemName: isLikedByMe ? "heart.fill" : "heart")
                Text("\(count)")
                    .monospacedDigit()
            }
            .font(.caption.weight(.medium))
            .foregroundStyle(isLikedByMe ? .red : .secondary)
        }
        .buttonStyle(.plain)
        .disabled(service == nil || isLoading)
        .accessibilityLabel(isLikedByMe ? "Unlike" : "Like")
        .accessibilityValue("\(count) likes")
        .task(id: "\(logID?.uuidString ?? "")-\(reviewID?.uuidString ?? "")") {
            await loadState()
        }
    }

    private func loadState() async {
        guard let service else { return }
        do {
            let state = try await service.fetchLikeState(logID: logID, reviewID: reviewID)
            count = state.count
            isLikedByMe = state.isLikedByMe
        } catch {
            // Likes are supplemental; content remains readable when this request fails.
        }
    }

    private func toggle() {
        guard let service else { return }
        isLoading = true
        Task {
            do {
                let state = try await service.toggleLike(logID: logID, reviewID: reviewID)
                count = state.count
                isLikedByMe = state.isLikedByMe
            } catch {
                // Preserve the last known state if a toggle fails.
            }
            isLoading = false
        }
    }
}
