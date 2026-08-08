import SwiftUI

struct FollowProfileButton: View {
    let userID: UUID
    let service: (any RelationshipServing)?

    @State private var relationship: Relationship?
    @State private var isLoading = false

    init(userID: UUID, service: (any RelationshipServing)? = nil) {
        self.userID = userID
        if let service {
            self.service = service
        } else {
            do {
                self.service = RelationshipService(client: try SupabaseClientProvider.makeClient())
            } catch {
                self.service = nil
            }
        }
    }

    private var title: String {
        switch relationship?.status {
        case .accepted: "Following"
        case .pending: "Requested"
        case nil: "Follow"
        }
    }

    var body: some View {
        Button(title) { updateRelationship() }
            .buttonStyle(.bordered)
            .disabled(service == nil || isLoading || relationship?.status == .pending)
            .accessibilityIdentifier("follow-profile-button")
            .task(id: userID) { await loadStatus() }
    }

    private func loadStatus() async {
        guard let service else { return }
        do {
            relationship = try await service.fetchFollowStatus(userID: userID)
        } catch {
            relationship = nil
        }
    }

    private func updateRelationship() {
        guard let service else { return }
        isLoading = true
        Task {
            do {
                if relationship?.status == .accepted {
                    try await service.unfollow(userID: userID)
                    relationship = nil
                } else if relationship == nil {
                    relationship = try await service.follow(userID: userID)
                }
            } catch {
                // The current state remains visible if the request fails.
            }
            isLoading = false
        }
    }
}
