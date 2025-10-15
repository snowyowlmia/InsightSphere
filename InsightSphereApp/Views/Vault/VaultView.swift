//
//  VaultView.swift
//  InsightSphere
//
//  View showing user's saved/favorited insights
//

import SwiftUI

struct VaultView: View {
    @StateObject private var viewModel = VaultViewModel()

    var body: some View {
        NavigationView {
            ZStack {
                Color.backgroundLight
                    .ignoresSafeArea()

                if viewModel.favorites.isEmpty {
                    emptyState
                } else {
                    ScrollView {
                        VStack(spacing: Spacing.lg) {
                            // Favorites limit indicator (for free users)
                            if viewModel.subscriptionTier == "free" {
                                favoritesLimitBanner
                            }

                            LazyVStack(spacing: Spacing.md) {
                                ForEach(viewModel.favorites) { item in
                                    InsightListItem(insight: item)
                                }
                            }
                        }
                        .padding(.horizontal, Spacing.lg)
                        .padding(.top, Spacing.lg)
                        .padding(.bottom, 100) // Space for bottom tab bar
                    }
                }
            }
            .navigationTitle("Vault")
            .navigationBarTitleDisplayMode(.large)
        }
    }

    // MARK: - Favorites Limit Banner
    private var favoritesLimitBanner: some View {
        HStack(spacing: Spacing.md) {
            VStack(alignment: .leading, spacing: 4) {
                Text("\(viewModel.favorites.count) / \(viewModel.favoritesLimit) Favorites")
                    .font(.labelLarge)
                    .foregroundColor(.textPrimary)

                Text("Upgrade for unlimited favorites")
                    .font(.labelSmall)
                    .foregroundColor(.textSecondary)
            }

            Spacer()

            if viewModel.favorites.count >= viewModel.favoritesLimit {
                Button(action: {}) {
                    Text("Upgrade")
                        .font(.labelMedium)
                        .foregroundColor(.white)
                        .padding(.horizontal, Spacing.lg)
                        .padding(.vertical, Spacing.sm)
                        .background(Color.primary)
                        .cornerRadius(CornerRadius.small)
                }
            }
        }
        .padding(Spacing.md)
        .background(Color.info.opacity(0.1))
        .cornerRadius(CornerRadius.medium)
    }

    // MARK: - Empty State
    private var emptyState: some View {
        VStack(spacing: Spacing.lg) {
            Image(systemName: "bookmark")
                .font(.system(size: 64))
                .foregroundColor(.textLight)

            VStack(spacing: Spacing.sm) {
                Text("No Saved Insights")
                    .font(.titleMedium)
                    .foregroundColor(.textPrimary)

                Text("Tap the bookmark icon to save insights you love")
                    .font(.bodyMedium)
                    .foregroundColor(.textSecondary)
                    .multilineTextAlignment(.center)
            }
        }
        .padding(.horizontal, Spacing.xxl)
    }
}

#Preview {
    VaultView()
}
