//
//  InsightDetailView.swift
//  InsightSphere
//
//  Main view showing an insight with 3-layer progressive disclosure
//

import SwiftUI

struct InsightDetailView: View {
    let insight: Insight

    @State private var expandedInsights: Set<String> = []
    @State private var isDeepDiveExpanded: Bool = false

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                // MARK: - Layer 1: Always Visible
                layer1TitleAndTLDR

                Divider()

                // MARK: - Layer 2: Core Insights (Expandable)
                layer2CoreInsights

                Divider()

                // MARK: - Layer 3: Deep Dive (Expandable)
                layer3DeepDive

                Divider()

                // MARK: - Metadata Footer
                metadataFooter
            }
        }
        .background(Color.white)
    }

    // MARK: - Layer 1: Title + TL;DR
    private var layer1TitleAndTLDR: some View {
        VStack(alignment: .leading, spacing: 16) {
            // Category tag
            HStack {
                Text(insight.category)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(.morandiBlue)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(Color.morandiBlue.opacity(0.15))
                    .cornerRadius(20)

                Spacer()

                // Action buttons
                HStack(spacing: 16) {
                    Button(action: {}) {
                        Image(systemName: "bookmark")
                            .font(.system(size: 18))
                            .foregroundColor(.textSecondary)
                    }

                    Button(action: {}) {
                        Image(systemName: "square.and.arrow.up")
                            .font(.system(size: 18))
                            .foregroundColor(.textSecondary)
                    }
                }
            }

            // Title
            Text(insight.title)
                .font(.system(size: 24, weight: .bold))
                .foregroundColor(.textPrimary)
                .lineSpacing(4)

            // TL;DR box
            VStack(alignment: .leading, spacing: 8) {
                Text("TL;DR")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(.morandiBlue)

                Text(insight.tldr)
                    .font(.system(size: 14))
                    .foregroundColor(.textPrimary)
                    .lineSpacing(4)
            }
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color.morandiBlue.opacity(0.1))
            .overlay(
                Rectangle()
                    .fill(Color.morandiBlue)
                    .frame(width: 4),
                alignment: .leading
            )
            .cornerRadius(8)

            // Metadata row
            HStack(spacing: 16) {
                HStack(spacing: 4) {
                    Image(systemName: "clock")
                        .font(.system(size: 11))
                    Text("\(insight.readTime) 快读")
                        .font(.system(size: 11))
                }

                HStack(spacing: 4) {
                    Image(systemName: "person")
                        .font(.system(size: 11))
                    Text(extractGuestName(from: insight.metadata.guest))
                        .font(.system(size: 11))
                }

                HStack(spacing: 4) {
                    Image(systemName: "calendar")
                        .font(.system(size: 11))
                    Text(insight.metadata.published)
                        .font(.system(size: 11))
                }

                Spacer()
            }
            .foregroundColor(.textSecondary)
        }
        .padding(20)
    }

    // MARK: - Layer 2: Core Insights
    private var layer2CoreInsights: some View {
        VStack(spacing: 0) {
            // Section header
            HStack {
                Text("核心洞察 (\(insight.coreInsights.count)个)")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.textPrimary)

                Spacer()

                HStack(spacing: 4) {
                    Image(systemName: "clock")
                        .font(.system(size: 10))
                    Text(insight.readTime)
                        .font(.system(size: 11))
                }
                .foregroundColor(.textSecondary)
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 16)
            .background(Color.gray.opacity(0.05))

            // Core insights list
            ForEach(insight.coreInsights) { coreInsight in
                CoreInsightRow(
                    coreInsight: coreInsight,
                    isExpanded: expandedInsights.contains(coreInsight.id),
                    onToggle: {
                        withAnimation(.easeInOut(duration: 0.3)) {
                            if expandedInsights.contains(coreInsight.id) {
                                expandedInsights.remove(coreInsight.id)
                            } else {
                                expandedInsights.insert(coreInsight.id)
                            }
                        }
                    }
                )

                if coreInsight.id != insight.coreInsights.last?.id {
                    Divider()
                        .padding(.leading, 20)
                }
            }
        }
    }

    // MARK: - Layer 3: Deep Dive
    private var layer3DeepDive: some View {
        VStack(spacing: 0) {
            // Section header (toggleable)
            Button(action: {
                withAnimation(.easeInOut(duration: 0.3)) {
                    isDeepDiveExpanded.toggle()
                }
            }) {
                HStack {
                    Text("深度解读")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.textPrimary)

                    HStack(spacing: 4) {
                        Image(systemName: "clock")
                            .font(.system(size: 10))
                        Text("\(insight.deepDiveTime) 精读")
                            .font(.system(size: 11))
                    }
                    .foregroundColor(.textSecondary)

                    Spacer()

                    Image(systemName: isDeepDiveExpanded ? "chevron.up" : "chevron.down")
                        .font(.system(size: 14))
                        .foregroundColor(.textSecondary)
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 16)
                .background(Color.white)
                .contentShape(Rectangle())
            }
            .buttonStyle(PlainButtonStyle())

            // Deep dive content
            if isDeepDiveExpanded {
                VStack(alignment: .leading, spacing: 20) {
                    ForEach(insight.deepDive.sections) { section in
                        VStack(alignment: .leading, spacing: 12) {
                            if let heading = section.heading {
                                Text(heading)
                                    .font(.system(size: 18, weight: .bold))
                                    .foregroundColor(.textPrimary)
                            }

                            ForEach(Array(section.content.enumerated()), id: \.offset) { _, block in
                                ContentBlockView(block: block)
                            }
                        }
                    }
                }
                .padding(20)
                .transition(.opacity.combined(with: .move(edge: .top)))
            }
        }
    }

    // MARK: - Metadata Footer
    private var metadataFooter: some View {
        VStack(alignment: .leading, spacing: 10) {
            metadataRow(icon: "🎧", label: "原播客", value: insight.metadata.podcast)
            metadataRow(icon: "👤", label: "嘉宾", value: insight.metadata.guest)
            metadataRow(icon: "⏱️", label: "时长", value: insight.metadata.duration)
            metadataRow(icon: "📅", label: "发布", value: insight.metadata.published)

            HStack(spacing: 4) {
                Text("🔗")
                Text("链接：")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(.textSecondary)
                Link(insight.metadata.link, destination: URL(string: "https://\(insight.metadata.link)")!)
                    .font(.system(size: 12))
                    .foregroundColor(.morandiBlue)
            }
        }
        .padding(20)
        .background(Color.gray.opacity(0.05))
    }

    private func metadataRow(icon: String, label: String, value: String) -> some View {
        HStack(spacing: 4) {
            Text(icon)
            Text("\(label)：")
                .font(.system(size: 12, weight: .semibold))
                .foregroundColor(.textSecondary)
            Text(value)
                .font(.system(size: 12))
                .foregroundColor(.textPrimary)
        }
    }

    private func extractGuestName(from fullName: String) -> String {
        if let range = fullName.range(of: "（") {
            return String(fullName[..<range.lowerBound])
        }
        return fullName
    }
}

// MARK: - Core Insight Row Component
struct CoreInsightRow: View {
    let coreInsight: CoreInsight
    let isExpanded: Bool
    let onToggle: () -> Void

    var body: some View {
        Button(action: onToggle) {
            VStack(alignment: .leading, spacing: 0) {
                // Collapsed state
                HStack(alignment: .top, spacing: 12) {
                    Text(coreInsight.emoji)
                        .font(.system(size: 24))

                    VStack(alignment: .leading, spacing: 6) {
                        Text(coreInsight.title)
                            .font(.system(size: 15, weight: .bold))
                            .foregroundColor(.textPrimary)
                            .multilineTextAlignment(.leading)

                        Text(coreInsight.preview)
                            .font(.system(size: 13))
                            .foregroundColor(.textSecondary)
                            .lineSpacing(3)
                            .multilineTextAlignment(.leading)
                    }

                    Spacer()

                    Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                        .font(.system(size: 12))
                        .foregroundColor(.textSecondary)
                        .padding(.top, 4)
                }
                .padding(20)

                // Expanded content
                if isExpanded {
                    VStack(alignment: .leading, spacing: 12) {
                        ForEach(Array(coreInsight.expandedContent.paragraphs.enumerated()), id: \.offset) { _, block in
                            ContentBlockView(block: block)
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 20)
                    .padding(.leading, 36) // Indent to align with text
                    .transition(.opacity.combined(with: .move(edge: .top)))
                }
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(PlainButtonStyle())
        .background(
            isExpanded ? Color.gray.opacity(0.03) : Color.white
        )
    }
}

#Preview {
    InsightDetailView(insight: StaticInsights.julieZhuoInsight)
}
