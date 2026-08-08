import SwiftUI

struct LogMusicView: View {
    let musicWorkID: UUID
    let ratingService: RatingService?
    let logService: LogService?
    let existingRating: Rating?
    var onPublished: (() -> Void)?

    @Environment(\.dismiss) private var dismiss
    @State private var ratingValue: Double?
    @State private var shortComment = ""
    @State private var visibility: ContentVisibility = .public
    @State private var hasListenedDate = false
    @State private var listenedAt = Date()
    @State private var errorMessage: String?
    @State private var isSaving = false

    init(
        musicWorkID: UUID,
        ratingService: RatingService?,
        logService: LogService?,
        existingRating: Rating? = nil,
        onPublished: (() -> Void)? = nil,
    ) {
        self.musicWorkID = musicWorkID
        self.ratingService = ratingService
        self.logService = logService
        self.existingRating = existingRating
        self.onPublished = onPublished
        _ratingValue = State(initialValue: existingRating?.value)
        _visibility = State(initialValue: existingRating?.visibility ?? .public)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Your rating") {
                    RatingInputView(value: $ratingValue)
                }
                Section("A note") {
                    TextField("How did it land?", text: $shortComment, axis: .vertical)
                        .lineLimit(3...6)
                        .onChange(of: shortComment) { _, value in
                            if value.count > 500 {
                                shortComment = String(value.prefix(500))
                            }
                        }
                    Text("\(shortComment.count)/500")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Section("Visibility") {
                    Picker("Who can see this?", selection: $visibility) {
                        ForEach(ContentVisibility.allCases, id: \.self) { visibility in
                            Text(visibility.title).tag(visibility)
                        }
                    }
                }
                Section("Listened date") {
                    Toggle("Add date", isOn: $hasListenedDate)
                    if hasListenedDate {
                        DatePicker("Date", selection: $listenedAt, displayedComponents: .date)
                    }
                }
                if let errorMessage {
                    Section { Text(errorMessage).foregroundStyle(.red) }
                }
            }
            .navigationTitle("Log music")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(isSaving ? "Publishing…" : "Publish") { publish() }
                        .disabled(isSaving)
                }
            }
        }
    }

    private func publish() {
        if let error = RatingLogValidation.validate(rating: ratingValue)
            ?? RatingLogValidation.validate(shortComment: shortComment) {
            errorMessage = error.localizedDescription
            return
        }
        guard let ratingService, let logService else {
            errorMessage = "Logging is unavailable. Check your Supabase configuration."
            return
        }

        isSaving = true
        errorMessage = nil
        Task {
            do {
                let ratingID: UUID?
                if let ratingValue {
                    ratingID = try await ratingService.upsertRating(
                        musicWorkID: musicWorkID,
                        value: ratingValue,
                        visibility: visibility
                    ).id
                } else {
                    ratingID = nil
                }
                _ = try await logService.createLog(
                    LogInput(
                        musicWorkID: musicWorkID,
                        releaseEditionID: nil,
                        ratingID: ratingID,
                        shortComment: shortComment.isEmpty ? nil : shortComment,
                        listenedAt: hasListenedDate ? listenedAt : nil,
                        visibility: visibility
                    )
                )
                onPublished?()
                dismiss()
            } catch {
                errorMessage = error.localizedDescription
            }
            isSaving = false
        }
    }
}
