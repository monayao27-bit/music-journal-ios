import Foundation

enum RatingLogValidationError: LocalizedError, Equatable {
    case invalidRating
    case shortCommentTooLong

    var errorDescription: String? {
        switch self {
        case .invalidRating:
            "Ratings must be in half-star steps from 0.5 to 5.0."
        case .shortCommentTooLong:
            "Short comments must be 500 characters or fewer."
        }
    }
}

enum RatingLogValidation {
    static let allowedRatingValues: Set<Double> = [0.5, 1, 1.5, 2, 2.5, 3, 3.5, 4, 4.5, 5]

    static func validate(rating: Double?) -> RatingLogValidationError? {
        guard let rating else { return nil }
        return allowedRatingValues.contains(rating) ? nil : .invalidRating
    }

    static func validate(shortComment: String) -> RatingLogValidationError? {
        shortComment.count <= 500 ? nil : .shortCommentTooLong
    }
}
