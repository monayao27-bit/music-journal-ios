import Foundation
import Supabase

struct ImageUploadService {
    private let client: SupabaseClient
    private let bucket = "profile-media"

    init(client: SupabaseClient) {
        self.client = client
    }

    func uploadAvatar(imageData: Data) async throws -> URL {
        try await upload(imageData: imageData, kind: "avatar")
    }

    func uploadCoverImage(imageData: Data) async throws -> URL {
        try await upload(imageData: imageData, kind: "cover")
    }

    private func upload(imageData: Data, kind: String) async throws -> URL {
        guard let userID = try await AuthService(client: client).currentUserId() else {
            throw AuthServiceError.signedOut
        }
        let path = "\(userID.uuidString)/\(kind)-\(UUID().uuidString).jpg"
        try await client.storage
            .from(bucket)
            .upload(
                path: path,
                file: imageData,
                options: FileOptions(cacheControl: "3600", contentType: "image/jpeg", upsert: false)
            )
        return try client.storage.from(bucket).getPublicURL(path: path)
    }
}
