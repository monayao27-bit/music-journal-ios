import SwiftUI

struct ReviewDetailView: View {
    let reviewID: UUID
    let service: (any ReviewServing)?
    @State private var review: Review?
    @State private var errorMessage: String?
    @State private var isLoading: Bool

    init(
        reviewID: UUID,
        review: Review? = nil,
        service: (any ReviewServing)? = nil
    ) {
        self.reviewID = reviewID
        self.service = service
        _review = State(initialValue: review)
        _isLoading = State(initialValue: review == nil)
    }

    var body: some View {
        Group {
            if isLoading {
                MJLoadingView(message: "Opening review…")
            } else if let errorMessage {
                MJErrorView(message: errorMessage, retry: { Task { @MainActor in await loadReview() } })
            } else if let review {
                reviewContent(review)
            } else {
                MJEmptyState(
                    title: "Review not found",
                    message: "This review may be private or unavailable.",
                    systemImage: "doc.text.magnifyingglass"
                )
            }
        }
        .navigationTitle("Review")
        .navigationBarTitleDisplayMode(.inline)
        .task {
            if review == nil { await loadReview() }
        }
    }

    private func reviewContent(_ review: Review) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                VStack(alignment: .leading, spacing: 10) {
                    Text(review.title)
                        .font(.system(size: 34, weight: .medium, design: .serif))
                        .tracking(-0.4)
                        .fixedSize(horizontal: false, vertical: true)
                    HStack(spacing: 8) {
                        Text(review.status == .published ? "Published" : "Draft")
                        if let date = review.publishedAt ?? review.createdAt {
                            Text("·")
                            Text(date.formatted(date: .abbreviated, time: .omitted))
                        }
                    }
                    .font(.caption.weight(.medium))
                    .foregroundStyle(.secondary)
                    LikeButton(reviewID: review.id)
                }

                Rectangle()
                    .fill(.quaternary)
                    .frame(height: 1)

                Text(review.body)
                    .font(.system(.body, design: .serif))
                    .lineSpacing(8)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .textSelection(.enabled)
            }
            .padding(.horizontal, 24)
            .padding(.vertical, 32)
            .frame(maxWidth: 680, alignment: .leading)
        }
    }

    private func loadReview() async {
        guard let service else {
            errorMessage = "Reviews are unavailable."
            isLoading = false
            return
        }
        isLoading = true
        errorMessage = nil
        do {
            review = try await service.fetchReview(id: reviewID)
        } catch {
            errorMessage = error.localizedDescription
        }
        isLoading = false
    }
}
