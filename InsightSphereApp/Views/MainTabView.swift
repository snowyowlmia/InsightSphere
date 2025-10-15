//
//  MainTabView.swift
//  InsightSphere
//
//  Main tab navigation: Home, History, Vault, Settings
//

import SwiftUI

struct MainTabView: View {
    @State private var selectedTab: Tab = .home

    enum Tab {
        case home
        case history
        case vault
        case settings
    }

    var body: some View {
        ZStack(alignment: .bottom) {
            // Main content
            Group {
                switch selectedTab {
                case .home:
                    HomeView()
                case .history:
                    HistoryView()
                case .vault:
                    VaultView()
                case .settings:
                    SettingsView()
                }
            }

            // Custom bottom tab bar
            bottomTabBar
        }
        .ignoresSafeArea(.keyboard)
    }

    // MARK: - Bottom Tab Bar
    private var bottomTabBar: some View {
        HStack(spacing: 0) {
            tabButton(
                tab: .home,
                icon: "house.fill",
                label: "Home"
            )

            tabButton(
                tab: .history,
                icon: "clock.fill",
                label: "History"
            )

            tabButton(
                tab: .vault,
                icon: "bookmark.fill",
                label: "Vault"
            )

            tabButton(
                tab: .settings,
                icon: "gearshape.fill",
                label: "Settings"
            )
        }
        .padding(.horizontal, Spacing.sm)
        .padding(.top, Spacing.sm)
        .padding(.bottom, Spacing.md)
        .background(
            Color.backgroundCard
                .shadow(color: Color.black.opacity(0.08), radius: 16, x: 0, y: -4)
        )
        .ignoresSafeArea(.keyboard)
    }

    // MARK: - Tab Button Component
    private func tabButton(tab: Tab, icon: String, label: String) -> some View {
        Button(action: {
            withAnimation(.easeInOut(duration: 0.2)) {
                selectedTab = tab
            }
        }) {
            VStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.system(size: 22))
                    .foregroundColor(selectedTab == tab ? .primary : .textLight)

                Text(label)
                    .font(.labelSmall)
                    .foregroundColor(selectedTab == tab ? .primary : .textLight)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, Spacing.xs)
        }
    }
}

#Preview {
    MainTabView()
}
