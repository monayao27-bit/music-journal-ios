import Foundation

enum LikeValidationError: LocalizedError, Equatable {
    case exactlyOneTargetRequired

    var errorDescription: String? {
        "Choose exactly one log or review to like."
    }
}

enum LikeValidation {
    static func validate(logID: UUID?, reviewID: UUID?) -> LikeValidationError? {
        (logID == nil) == (reviewID == nil) ? .exactlyOneTargetRequired : nil
    }
}
