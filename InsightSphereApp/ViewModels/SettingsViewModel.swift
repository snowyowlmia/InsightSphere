//
//  SettingsViewModel.swift
//  InsightSphere
//
//  View model for settings view
//

import Foundation

@MainActor
class SettingsViewModel: ObservableObject {
    @Published var userName: String = "User"
    @Published var userEmail: String = "user@example.com"
    @Published var subscriptionTier: String = "free"

    var userInitials: String {
        let components = userName.split(separator: " ")
        if components.count >= 2 {
            return String(components[0].prefix(1) + components[1].prefix(1)).uppercased()
        } else {
            return String(userName.prefix(2)).uppercased()
        }
    }

    init() {
        loadUserProfile()
    }

    func loadUserProfile() {
        // TODO: Replace with API call (GET /api/users/me)
        // Mock data for now
        userName = "Guest User"
        userEmail = "guest@insightsphere.app"
        subscriptionTier = "free"
    }

    func signOut() {
        // TODO: Implement sign out logic
        // 1. Clear auth token from Keychain
        // 2. Clear user data
        // 3. Navigate to login screen
    }
}
