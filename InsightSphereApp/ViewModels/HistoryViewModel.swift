//
//  HistoryViewModel.swift
//  InsightSphere
//
//  View model for history view
//

import Foundation

@MainActor
class HistoryViewModel: ObservableObject {
    @Published var history: [InsightSummary] = []
    @Published var isLoading: Bool = false

    init() {
        loadHistory()
    }

    func loadHistory() {
        // TODO: Replace with API call (GET /api/insights/history)
        // Mock data for now
        history = []
    }
}
