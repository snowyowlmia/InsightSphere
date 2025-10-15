//
//  HistoryView.swift
//  InsightSphere
//
//  View showing user's insight generation history
//

import SwiftUI

struct HistoryView: View {
    @StateObject private var viewModel = HistoryViewModel()

    var body: some View {
        NavigationView {
            ZStack {
                Color.backgroundLight
                    .ignoresSafeArea()

                if viewModel.history.isEmpty {
                    emptyState
                } else {
                    ScrollView {
                        LazyVStack(spacing: Spacing.md) {
                            ForEach(viewModel.history) { item in
                                InsightListItem(insight: item)
                            }
                        }
                        .padding(.horizontal, Spacing.lg)
                        .padding(.top, Spacing.lg)
                        .padding(.bottom, 100) // Space for bottom tab bar
                    }
                }
            }
            .navigationTitle("History")
            .navigationBarTitleDisplayMode(.large)
        }
    }

    // MARK: - Empty State
    private var emptyState: some View {
        VStack(spacing: Spacing.lg) {
            Image(systemName: "clock")
                .font(.system(size: 64))
                .foregroundColor(.textLight)

            VStack(spacing: Spacing.sm) {
                Text("No History Yet")
                    .font(.titleMedium)
                    .foregroundColor(.textPrimary)

                Text("Your generated insights will appear here")
                    .font(.bodyMedium)
                    .foregroundColor(.textSecondary)
                    .multilineTextAlignment(.center)
            }
        }
        .padding(.horizontal, Spacing.xxl)
    }
}

#Preview {
    HistoryView()
}
