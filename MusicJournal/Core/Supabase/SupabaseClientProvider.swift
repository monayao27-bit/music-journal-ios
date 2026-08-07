import Foundation
import Supabase

struct SupabaseConfiguration: Equatable {
    let url: URL
    let anonKey: String

    static func load(from bundle: Bundle = .main) throws -> Self {
        guard let urlString = bundle.object(forInfoDictionaryKey: "SUPABASE_URL") as? String,
              let url = URL(string: urlString),
              let scheme = url.scheme,
              !scheme.isEmpty else {
            throw SupabaseConfigurationError.missingURL
        }

        guard let anonKey = bundle.object(forInfoDictionaryKey: "SUPABASE_ANON_KEY") as? String,
              !anonKey.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            throw SupabaseConfigurationError.missingAnonKey
        }

        return Self(url: url, anonKey: anonKey)
    }
}

enum SupabaseConfigurationError: LocalizedError, Equatable {
    case missingURL
    case missingAnonKey

    var errorDescription: String? {
        switch self {
        case .missingURL:
            "SUPABASE_URL is missing. Add it to Configuration/Supabase.xcconfig."
        case .missingAnonKey:
            "SUPABASE_ANON_KEY is missing. Add it to Configuration/Supabase.xcconfig."
        }
    }
}

enum SupabaseClientProvider {
    static func makeClient(configuration: SupabaseConfiguration? = nil) throws -> SupabaseClient {
        let configuration = try configuration ?? .load()
        return SupabaseClient(supabaseURL: configuration.url, supabaseKey: configuration.anonKey)
    }
}
