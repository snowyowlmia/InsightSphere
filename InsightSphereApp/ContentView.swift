//
//  ContentView.swift
//  InsightSphere (洞见寰宇)
//
//  Main app view with tab navigation between insights
//

import SwiftUI

struct ContentView: View {
    @State private var selectedTab = 0

    private let insights = StaticInsights.allInsights

    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // App header
                headerView

                // Tab navigation
                tabBar

                // Content
                TabView(selection: $selectedTab) {
                    ForEach(Array(insights.enumerated()), id: \.element.id) { index, insight in
                        InsightDetailView(insight: insight)
                            .tag(index)
                    }
                }
                .tabViewStyle(PageTabViewStyle(indexDisplayMode: .never))
            }
            .navigationBarHidden(true)
        }
    }

    // MARK: - Header
    private var headerView: some View {
        VStack(spacing: 8) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("InsightSphere")
                        .font(.system(size: 22, weight: .bold))
                        .foregroundColor(.textPrimary)

                    Text("洞见寰宇")
                        .font(.system(size: 13))
                        .foregroundColor(.textSecondary)
                }

                Spacer()

                Button(action: {}) {
                    Image(systemName: "gearshape")
                        .font(.system(size: 20))
                        .foregroundColor(.textSecondary)
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 16)
            .padding(.bottom, 12)

            // Description
            Text("Progressive Disclosure 交互演示")
                .font(.system(size: 12))
                .foregroundColor(.textSecondary)
                .frame(maxWidth: .infinity)
                .padding(.bottom, 12)
        }
        .background(Color.white)
        .overlay(
            Rectangle()
                .fill(Color.gray.opacity(0.2))
                .frame(height: 1),
            alignment: .bottom
        )
    }

    // MARK: - Tab Bar
    private var tabBar: some View {
        HStack(spacing: 0) {
            ForEach(Array(insights.enumerated()), id: \.element.id) { index, insight in
                Button(action: {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        selectedTab = index
                    }
                }) {
                    VStack(spacing: 8) {
                        Text(insight.category)
                            .font(.system(size: 13, weight: selectedTab == index ? .semibold : .regular))
                            .foregroundColor(selectedTab == index ? .morandiBlue : .textSecondary)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 12)

                        // Active indicator
                        Rectangle()
                            .fill(selectedTab == index ? Color.morandiBlue : Color.clear)
                            .frame(height: 3)
                    }
                }
                .frame(maxWidth: .infinity)
            }
        }
        .background(Color.white)
        .overlay(
            Rectangle()
                .fill(Color.gray.opacity(0.2))
                .frame(height: 1),
            alignment: .bottom
        )
    }
}

#Preview {
    ContentView()
}
