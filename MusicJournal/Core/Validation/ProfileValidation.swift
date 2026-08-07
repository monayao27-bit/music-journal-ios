import Foundation

enum ProfileValidationError: LocalizedError, Equatable {
    case usernameRequired
    case usernameMustBeLowercase
    case usernameLength
    case usernameCharacters
    case usernameBoundary
    case usernameConsecutiveDots
    case displayNameRequired
    case displayNameLength
    case bioLength

    var errorDescription: String? {
        switch self {
        case .usernameRequired: "Choose a username."
        case .usernameMustBeLowercase: "Usernames must use lower-case letters."
        case .usernameLength: "Username must be 3–24 characters."
        case .usernameCharacters: "Use letters, numbers, underscores, or dots only."
        case .usernameBoundary: "A username cannot start or end with a dot."
        case .usernameConsecutiveDots: "A username cannot contain consecutive dots."
        case .displayNameRequired: "Enter a display name."
        case .displayNameLength: "Display name must be 1–50 characters."
        case .bioLength: "Bio must be 160 characters or fewer."
        }
    }
}

enum ProfileValidation {
    static func validate(username: String) -> ProfileValidationError? {
        guard !username.isEmpty else { return .usernameRequired }
        guard username == username.lowercased() else { return .usernameMustBeLowercase }
        guard (3...24).contains(username.count) else { return .usernameLength }
        guard username.range(of: "^[a-z0-9_.]+$", options: .regularExpression) != nil else {
            return .usernameCharacters
        }
        guard !username.hasPrefix("."), !username.hasSuffix(".") else { return .usernameBoundary }
        guard !username.contains("..") else { return .usernameConsecutiveDots }
        return nil
    }

    static func validate(displayName: String) -> ProfileValidationError? {
        let name = displayName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !name.isEmpty else { return .displayNameRequired }
        guard name.count <= 50 else { return .displayNameLength }
        return nil
    }

    static func validate(bio: String) -> ProfileValidationError? {
        bio.count <= 160 ? nil : .bioLength
    }

    static func validate(username: String, displayName: String, bio: String) -> ProfileValidationError? {
        validate(username: username)
            ?? validate(displayName: displayName)
            ?? validate(bio: bio)
    }
}
