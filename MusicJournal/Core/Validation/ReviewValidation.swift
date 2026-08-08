import Foundation

enum ReviewValidationError: LocalizedError, Equatable {
    case titleRequired
    case titleTooLong
    case bodyRequired

    var errorDescription: String? {
        switch self {
        case .titleRequired:
            "A review title is required."
        case .titleTooLong:
            "Review titles must be 200 characters or fewer."
        case .bodyRequired:
            "A review needs some writing before it can be saved."
        }
    }
}

enum ReviewValidation {
    static func validate(title: String) -> ReviewValidationError? {
        let trimmedTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmedTitle.isEmpty { return .titleRequired }
        return trimmedTitle.count <= 200 ? nil : .titleTooLong
    }

    static func validate(body: String) -> ReviewValidationError? {
        body.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? .bodyRequired : nil
    }
}
