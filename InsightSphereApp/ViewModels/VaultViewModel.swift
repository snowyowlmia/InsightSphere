//
//  VaultViewModel.swift
//  InsightSphere
//
//  View model for vault (favorites) view
//

import Foundation

@MainActor
class VaultViewModel: ObservableObject {
    @Published var favorites: [InsightSummary] = []
    @Published var subscriptionTier: String = "free"
    @Published var favoritesLimit: Int = 10
    @Published var isLoading: Bool = false

    init() {
        loadFavorites()
    }

    func loadFavorites() {
        // TODO: Replace with API call (GET /api/favorites)
        // Mock data for now
        favorites = []
    }

    func removeFavorite(_ insightId: String) async throws {
        // TODO: Implement API call (DELETE /api/favorites/:insightId)
        favorites.removeAll { $0.id == insightId }
    }
}
