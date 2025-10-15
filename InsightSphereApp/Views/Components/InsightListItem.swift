//
//  InsightListItem.swift
//  InsightSphere
//
//  Reusable list item component for insights
//

import SwiftUI

struct InsightListItem: View {
    let insight: InsightSummary

    var body: some View {
        HStack(alignment: .top, spacing: Spacing.md) {
            // Thumbnail
            ZStack {
                if let thumbnailUrl = insight.thumbnailUrl, let url = URL(string: thumbnailUrl) {
                    AsyncImage(url: url) { image in
                        image
                            .resizable()
                            .aspectRatio(contentMode: .fill)
                    } placeholder: {
                        placeholderThumbnail
                    }
                } else {
                    placeholderThumbnail
                }
            }
            .frame(width: 80, height: 80)
            .cornerRadius(CornerRadius.medium)

            // Content
            VStack(alignment: .leading, spacing: Spacing.xs) {
                // Title
                Text(insight.title)
                    .font(.labelLarge)
                    .foregroundColor(.textPrimary)
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)

                // Channel name
                Text(insight.channelName)
                    .font(.labelSmall)
                    .foregroundColor(.textSecondary)
                    .lineLimit(1)

                // Category tag
                Text(insight.category)
                    .font(.system(size: 10, weight: .medium))
                    .foregroundColor(.primary)
                    .padding(.horizontal, Spacing.sm)
                    .padding(.vertical, 2)
                    .background(Color.primary.opacity(0.1))
                    .cornerRadius(4)
            }

            Spacer()

            // Chevron
            Image(systemName: "chevron.right")
                .font(.labelSmall)
                .foregroundColor(.textLight)
        }
        .padding(Spacing.md)
        .background(Color.backgroundCard)
        .cornerRadius(CornerRadius.medium)
        .lightShadow()
    }

    // MARK: - Placeholder Thumbnail
    private var placeholderThumbnail: some View {
        Rectangle()
            .fill(
                LinearGradient(
                    colors: [Color.primary.opacity(0.4), Color.primary],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .overlay(
                Image(systemName: "play.circle.fill")
                    .font(.system(size: 28))
                    .foregroundColor(.white)
            )
    }
}

#Preview {
    InsightListItem(
        insight: InsightSummary(
            id: "1",
            title: "How AI is Transforming Product Development",
            tldr: "A deep dive into AI-powered tools...",
            thumbnailUrl: nil,
            channelName: "Lenny's Podcast",
            category: "Product",
            createdAt: Date()
        )
    )
    .padding()
    .background(Color.backgroundLight)
}
