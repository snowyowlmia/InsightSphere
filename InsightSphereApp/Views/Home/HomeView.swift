//
//  HomeView.swift
//  InsightSphere
//
//  Main home screen with URL input and featured collections
//

import SwiftUI

struct HomeView: View {
    @StateObject private var viewModel = HomeViewModel()
    @State private var urlInput: String = ""
    @State private var isGenerating: Bool = false

    var body: some View {
        NavigationView {
            ZStack {
                Color.backgroundLight
                    .ignoresSafeArea()

                ScrollView {
                    VStack(spacing: Spacing.xl) {
                        // URL Input Section
                        urlInputSection

                        // Collections Section
                        if !viewModel.featuredCollections.isEmpty {
                            collectionsSection
                        }
                    }
                    .padding(.horizontal, Spacing.lg)
                    .padding(.top, Spacing.lg)
                    .padding(.bottom, 100) // Space for bottom tab bar
                }
            }
            .navigationTitle("InsightSphere")
            .navigationBarTitleDisplayMode(.large)
        }
    }

    // MARK: - URL Input Section
    private var urlInputSection: some View {
        VStack(alignment: .leading, spacing: Spacing.md) {
            Text("Generate Insights")
                .font(.titleLarge)
                .foregroundColor(.textPrimary)

            Text("Paste a YouTube video or podcast URL to extract insights")
                .font(.bodyMedium)
                .foregroundColor(.textSecondary)

            // URL Input Field
            HStack(spacing: Spacing.sm) {
                Image(systemName: "link")
                    .foregroundColor(.textLight)
                    .font(.bodyMedium)

                TextField("https://youtube.com/watch?v=...", text: $urlInput)
                    .font(.bodyMedium)
                    .foregroundColor(.textPrimary)
                    .autocapitalization(.none)
                    .autocorrectionDisabled()
                    .keyboardType(.URL)

                if !urlInput.isEmpty {
                    Button(action: { urlInput = "" }) {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundColor(.textLight)
                            .font(.bodyMedium)
                    }
                }
            }
            .padding(Spacing.md)
            .background(Color.backgroundCard)
            .cornerRadius(CornerRadius.medium)
            .lightShadow()

            // Generate Button
            Button(action: handleGenerate) {
                HStack(spacing: Spacing.sm) {
                    if isGenerating {
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle(tint: .white))
                            .scaleEffect(0.8)
                    } else {
                        Image(systemName: "sparkles")
                            .font(.bodyMedium)
                    }

                    Text(isGenerating ? "Generating..." : "Generate Insights")
                        .font(.labelLarge)
                        .fontWeight(.semibold)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, Spacing.md)
                .foregroundColor(.white)
                .background(urlInput.isEmpty ? Color.textLight : Color.primary)
                .cornerRadius(CornerRadius.medium)
                .lightShadow()
            }
            .disabled(urlInput.isEmpty || isGenerating)
        }
        .padding(Spacing.lg)
        .background(Color.backgroundCard)
        .cornerRadius(CornerRadius.large)
        .cardShadow()
    }

    // MARK: - Collections Section
    private var collectionsSection: some View {
        VStack(alignment: .leading, spacing: Spacing.md) {
            HStack {
                Text("Featured Collections")
                    .font(.titleMedium)
                    .foregroundColor(.textPrimary)

                Spacer()

                Button(action: {}) {
                    HStack(spacing: 4) {
                        Text("View All")
                            .font(.labelMedium)
                        Image(systemName: "chevron.right")
                            .font(.system(size: 10))
                    }
                    .foregroundColor(.primary)
                }
            }

            LazyVGrid(columns: [
                GridItem(.flexible(), spacing: Spacing.md),
                GridItem(.flexible(), spacing: Spacing.md)
            ], spacing: Spacing.md) {
                ForEach(viewModel.featuredCollections) { collection in
                    CollectionCard(collection: collection)
                }
            }
        }
    }

    // MARK: - Actions
    private func handleGenerate() {
        guard !urlInput.isEmpty else { return }

        isGenerating = true

        // TODO: Call API to generate insights
        // For now, simulate API call
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
            isGenerating = false
            // Navigate to insight detail
            print("Generated insight for URL: \(urlInput)")
        }
    }
}

// MARK: - Collection Card Component
struct CollectionCard: View {
    let collection: InsightCollection

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            // Thumbnail
            ZStack {
                Rectangle()
                    .fill(
                        LinearGradient(
                            colors: [Color.primary.opacity(0.6), Color.primary],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )

                VStack(spacing: 4) {
                    Image(systemName: collection.icon)
                        .font(.system(size: 28))
                        .foregroundColor(.white)

                    Text("\(collection.insightCount)")
                        .font(.labelSmall)
                        .foregroundColor(.white.opacity(0.9))
                }
            }
            .frame(height: 100)
            .cornerRadius(CornerRadius.medium)

            // Title
            Text(collection.name)
                .font(.labelLarge)
                .foregroundColor(.textPrimary)
                .lineLimit(2)
                .multilineTextAlignment(.leading)

            // Category
            Text(collection.category)
                .font(.labelSmall)
                .foregroundColor(.textSecondary)
        }
        .padding(Spacing.sm)
        .background(Color.backgroundCard)
        .cornerRadius(CornerRadius.medium)
        .lightShadow()
    }
}

// MARK: - Preview
#Preview {
    HomeView()
}
