//
//  SettingsView.swift
//  InsightSphere
//
//  Settings and user profile view
//

import SwiftUI

struct SettingsView: View {
    @StateObject private var viewModel = SettingsViewModel()

    var body: some View {
        NavigationView {
            ZStack {
                Color.backgroundLight
                    .ignoresSafeArea()

                ScrollView {
                    VStack(spacing: Spacing.xl) {
                        // User Profile Section
                        userProfileSection

                        // Subscription Section
                        subscriptionSection

                        // General Settings
                        generalSettingsSection

                        // About Section
                        aboutSection

                        // Sign Out Button
                        signOutButton
                    }
                    .padding(.horizontal, Spacing.lg)
                    .padding(.top, Spacing.lg)
                    .padding(.bottom, 100) // Space for bottom tab bar
                }
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.large)
        }
    }

    // MARK: - User Profile Section
    private var userProfileSection: some View {
        VStack(spacing: Spacing.md) {
            // Avatar
            Circle()
                .fill(
                    LinearGradient(
                        colors: [Color.primary.opacity(0.6), Color.primary],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: 80, height: 80)
                .overlay(
                    Text(viewModel.userInitials)
                        .font(.system(size: 32, weight: .semibold))
                        .foregroundColor(.white)
                )

            // Name and email
            VStack(spacing: 4) {
                Text(viewModel.userName)
                    .font(.titleMedium)
                    .foregroundColor(.textPrimary)

                Text(viewModel.userEmail)
                    .font(.bodySmall)
                    .foregroundColor(.textSecondary)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, Spacing.xl)
        .background(Color.backgroundCard)
        .cornerRadius(CornerRadius.large)
        .cardShadow()
    }

    // MARK: - Subscription Section
    private var subscriptionSection: some View {
        VStack(spacing: 0) {
            settingRow(
                icon: "crown.fill",
                title: "Subscription",
                value: viewModel.subscriptionTier == "free" ? "Free" : "Premium",
                action: {}
            )

            if viewModel.subscriptionTier == "free" {
                Divider()
                    .padding(.leading, 60)

                Button(action: {}) {
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Upgrade to Premium")
                                .font(.labelLarge)
                                .foregroundColor(.primary)

                            Text("Unlimited favorites and more")
                                .font(.labelSmall)
                                .foregroundColor(.textSecondary)
                        }

                        Spacer()

                        Image(systemName: "chevron.right")
                            .font(.labelSmall)
                            .foregroundColor(.textLight)
                    }
                    .padding(.horizontal, Spacing.lg)
                    .padding(.vertical, Spacing.md)
                }
            }
        }
        .background(Color.backgroundCard)
        .cornerRadius(CornerRadius.large)
        .cardShadow()
    }

    // MARK: - General Settings
    private var generalSettingsSection: some View {
        VStack(spacing: 0) {
            settingRow(
                icon: "globe",
                title: "Language",
                value: "English",
                action: {}
            )

            Divider()
                .padding(.leading, 60)

            settingRow(
                icon: "bell.fill",
                title: "Notifications",
                value: nil,
                action: {}
            )
        }
        .background(Color.backgroundCard)
        .cornerRadius(CornerRadius.large)
        .cardShadow()
    }

    // MARK: - About Section
    private var aboutSection: some View {
        VStack(spacing: 0) {
            settingRow(
                icon: "info.circle.fill",
                title: "About",
                value: "v1.0.0",
                action: {}
            )

            Divider()
                .padding(.leading, 60)

            settingRow(
                icon: "doc.text.fill",
                title: "Terms of Service",
                value: nil,
                action: {}
            )

            Divider()
                .padding(.leading, 60)

            settingRow(
                icon: "hand.raised.fill",
                title: "Privacy Policy",
                value: nil,
                action: {}
            )
        }
        .background(Color.backgroundCard)
        .cornerRadius(CornerRadius.large)
        .cardShadow()
    }

    // MARK: - Sign Out Button
    private var signOutButton: some View {
        Button(action: {}) {
            Text("Sign Out")
                .font(.labelLarge)
                .foregroundColor(.error)
                .frame(maxWidth: .infinity)
                .padding(.vertical, Spacing.md)
                .background(Color.backgroundCard)
                .cornerRadius(CornerRadius.large)
                .cardShadow()
        }
    }

    // MARK: - Setting Row Component
    private func settingRow(
        icon: String,
        title: String,
        value: String?,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            HStack(spacing: Spacing.md) {
                Image(systemName: icon)
                    .font(.system(size: 20))
                    .foregroundColor(.primary)
                    .frame(width: 28)

                Text(title)
                    .font(.bodyMedium)
                    .foregroundColor(.textPrimary)

                Spacer()

                if let value = value {
                    Text(value)
                        .font(.bodySmall)
                        .foregroundColor(.textSecondary)
                }

                Image(systemName: "chevron.right")
                    .font(.labelSmall)
                    .foregroundColor(.textLight)
            }
            .padding(.horizontal, Spacing.lg)
            .padding(.vertical, Spacing.md)
        }
    }
}

#Preview {
    SettingsView()
}
