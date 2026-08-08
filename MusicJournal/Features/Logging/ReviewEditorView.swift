import SwiftUI

struct ReviewEditorView: View {
    let musicWorkID: UUID
    let service: (any ReviewServing)?
    let review: Review?
    var onSaved: ((Review) -> Void)?

    @Environment(\.dismiss) private var dismiss
    @State private var title: String
    @State private var reviewBody: String
    @State private var visibility: ContentVisibility
    @State private var errorMessage: String?
    @State private var isSaving = false
    @State private var persistedReview: Review?

    init(
        musicWorkID: UUID,
        service: (any ReviewServing)? = nil,
        review: Review? = nil,
        onSaved: ((Review) -> Void)? = nil
    ) {
        self.musicWorkID = musicWorkID
        self.review = review
        self.onSaved = onSaved
        if let service {
            self.service = service
        } else {
            do {
                self.service = ReviewService(client: try SupabaseClientProvider.makeClient())
            } catch {
                self.service = nil
            }
        }
        _title = State(initialValue: review?.title ?? "")
        _reviewBody = State(initialValue: review?.body ?? "")
        _visibility = State(initialValue: review?.visibility ?? .public)
        _persistedReview = State(initialValue: review)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Title") {
                    TextField("Give it a title", text: $title)
                        .accessibilityIdentifier("review-title")
                    Text("\(title.count)/200")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                Section("Your review") {
                    TextEditor(text: $reviewBody)
                        .frame(minHeight: 240)
                        .accessibilityIdentifier("review-body")
                    Text("Write freely. Reviews are plain text for now.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                Section("Visibility") {
                    Picker("Who can read this?", selection: $visibility) {
                        ForEach(ContentVisibility.allCases, id: \.self) { visibility in
                            Text(visibility.title).tag(visibility)
                        }
                    }
                }

                if isSaving {
                    Section {
                        HStack(spacing: 10) {
                            ProgressView()
                            Text("Saving review…")
                                .foregroundStyle(.secondary)
                        }
                    }
                }

                if let errorMessage {
                    Section {
                        Text(errorMessage).foregroundStyle(.red)
                    }
                }
            }
            .navigationTitle(review == nil ? "Write a review" : "Edit review")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItemGroup(placement: .confirmationAction) {
                    Button("Save Draft") { save(status: .draft) }
                        .disabled(isSaving)
                    Button("Publish") { save(status: .published) }
                        .disabled(isSaving)
                }
            }
        }
    }

    private func save(status: ReviewStatus) {
        if let error = ReviewValidation.validate(title: title) ?? ReviewValidation.validate(body: reviewBody) {
            errorMessage = error.localizedDescription
            return
        }
        guard let service else {
            errorMessage = "Reviews are unavailable. Check your Supabase configuration."
            return
        }

        isSaving = true
        errorMessage = nil
        Task {
            do {
                let savedReview: Review
                if let review = persistedReview ?? review {
                    savedReview = try await service.updateReview(
                        ReviewUpdateInput(
                            id: review.id,
                            title: title,
                            body: reviewBody,
                            visibility: visibility,
                            status: status
                        )
                    )
                } else {
                    savedReview = try await service.createReview(
                        ReviewInput(
                            musicWorkID: musicWorkID,
                            releaseEditionID: nil,
                            ratingID: nil,
                            title: title,
                            body: reviewBody,
                            visibility: visibility,
                            status: status
                        )
                    )
                }
                onSaved?(savedReview)
                persistedReview = savedReview
                if status == .published {
                    dismiss()
                }
            } catch {
                errorMessage = error.localizedDescription
            }
            isSaving = false
        }
    }
}
