//
//  HomeViewModel.swift
//  InsightSphere
//
//  View model for home screen
//

import Foundation
import Combine

@MainActor
class HomeViewModel: ObservableObject {
    @Published var featuredCollections: [InsightCollection] = []
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?

    init() {
        loadFeaturedCollections()
    }

    // MARK: - Public Methods
    func loadFeaturedCollections() {
        // TODO: Replace with API call
        // Mock data for now
        featuredCollections = [
            InsightCollection(
                id: "1",
                name: "AI & Machine Learning",
                nameZh: "人工智能",
                category: "Technology",
                icon: "brain.head.profile",
                insightCount: 24,
                isFeatured: true
            ),
            InsightCollection(
                id: "2",
                name: "Product Management",
                nameZh: "产品管理",
                category: "Business",
                icon: "lightbulb.fill",
                insightCount: 18,
                isFeatured: true
            ),
            InsightCollection(
                id: "3",
                name: "Startup Stories",
                nameZh: "创业故事",
                category: "Entrepreneurship",
                icon: "rocket.fill",
                insightCount: 32,
                isFeatured: true
            ),
            InsightCollection(
                id: "4",
                name: "Design Thinking",
                nameZh: "设计思维",
                category: "Design",
                icon: "paintbrush.fill",
                insightCount: 15,
                isFeatured: true
            )
        ]
    }

    func generateInsight(from url: String) async throws -> String {
        // TODO: Implement API call
        // 1. Check cache (GET /api/sources/check?url={url})
        // 2. If cached, return insightId
        // 3. If not cached, generate (POST /api/insights/generate)
        throw NSError(domain: "NotImplemented", code: -1)
    }
}
