/// Routing states only. Authentication and session observation begin in Stage 1.
enum AppAuthState: Equatable {
    case loading
    case signedOut
    case signedInNeedsProfile
    case signedIn
}

