import Foundation

struct UITestReviewService: ReviewServing {
    private let userID = UUID(uuidString: "55555555-5555-5555-5555-555555555555")!

    func createReview(_ input: ReviewInput) async throws -> Review {
        makeReview(
            id: UUID(),
            musicWorkID: input.musicWorkID,
            title: input.title,
            body: input.body,
            visibility: input.visibility,
            status: input.status
        )
    }

    func updateReview(_ input: ReviewUpdateInput) async throws -> Review {
        makeReview(
            id: input.id,
            musicWorkID: UUID(uuidString: "44444444-4444-4444-4444-444444444444")!,
            title: input.title,
            body: input.body,
            visibility: input.visibility,
            status: input.status
        )
    }

    func fetchReview(id: UUID) async throws -> Review? { nil }
    func fetchProfileReviews(username: String) async throws -> [Review] { [] }
    func fetchMusicWorkReviews(musicWorkID: UUID) async throws -> [Review] { [] }

    private func makeReview(
        id: UUID,
        musicWorkID: UUID,
        title: String,
        body: String,
        visibility: ContentVisibility,
        status: ReviewStatus
    ) -> Review {
        Review(
            id: id,
            userID: userID,
            musicWorkID: musicWorkID,
            releaseEditionID: nil,
            ratingID: nil,
            title: title,
            body: body,
            visibility: visibility,
            status: status,
            createdAt: Date(),
            updatedAt: Date(),
            publishedAt: status == .published ? Date() : nil
        )
    }
}
