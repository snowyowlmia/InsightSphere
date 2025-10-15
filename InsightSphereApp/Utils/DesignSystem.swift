//
//  DesignSystem.swift
//  InsightSphere
//
//  Design system matching samplepages/* theme
//  Morandi Blue (#6B8DAA) design system
//

import SwiftUI

// MARK: - Colors
extension Color {
    // Primary Colors (Morandi Blue System)
    static let primary = Color(hex: "6B8DAA")
    static let primaryDark = Color(hex: "5A7A99")
    static let primaryLight = Color(hex: "8BA4BE")

    // Background Colors
    static let backgroundLight = Color(hex: "F0F4F8")
    static let backgroundCard = Color(hex: "FFFFFF")

    // Text Colors
    static let textPrimary = Color(hex: "334155")
    static let textSecondary = Color(hex: "64748B")
    static let textLight = Color(hex: "94A3B8")

    // Semantic Colors
    static let success = Color(hex: "10B981")
    static let warning = Color(hex: "F59E0B")
    static let error = Color(hex: "EF4444")
    static let info = Color(hex: "3B82F6")

    // Callout Colors (for progressive disclosure content)
    static let calloutBlue = Color(hex: "EBF5FF")
    static let calloutBlueBorder = Color(hex: "3B82F6")
    static let calloutYellow = Color(hex: "FEF3C7")
    static let calloutYellowBorder = Color(hex: "F59E0B")
    static let calloutGreen = Color(hex: "D1FAE5")
    static let calloutGreenBorder = Color(hex: "10B981")
    static let calloutRed = Color(hex: "FEE2E2")
    static let calloutRedBorder = Color(hex: "EF4444")
    static let calloutPurple = Color(hex: "EDE9FE")
    static let calloutPurpleBorder = Color(hex: "8B5CF6")

    // Legacy support (will be migrated)
    static let morandiBlue = Color.primary

    // Hex initializer
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 0, 0, 0)
        }

        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue:  Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}

// MARK: - Typography
extension Font {
    // Manrope font family (fallback to system if not available)
    static func manrope(size: CGFloat, weight: Font.Weight = .regular) -> Font {
        return .system(size: size, weight: weight, design: .rounded)
    }

    // Display styles
    static let displayLarge = Font.manrope(size: 32, weight: .bold)
    static let displayMedium = Font.manrope(size: 28, weight: .bold)
    static let displaySmall = Font.manrope(size: 24, weight: .bold)

    // Title styles
    static let titleLarge = Font.manrope(size: 22, weight: .semibold)
    static let titleMedium = Font.manrope(size: 18, weight: .semibold)
    static let titleSmall = Font.manrope(size: 16, weight: .semibold)

    // Body styles
    static let bodyLarge = Font.manrope(size: 16, weight: .regular)
    static let bodyMedium = Font.manrope(size: 14, weight: .regular)
    static let bodySmall = Font.manrope(size: 12, weight: .regular)

    // Label styles
    static let labelLarge = Font.manrope(size: 14, weight: .medium)
    static let labelMedium = Font.manrope(size: 12, weight: .medium)
    static let labelSmall = Font.manrope(size: 10, weight: .medium)
}

// MARK: - Spacing
struct Spacing {
    static let xs: CGFloat = 4
    static let sm: CGFloat = 8
    static let md: CGFloat = 12
    static let lg: CGFloat = 16
    static let xl: CGFloat = 20
    static let xxl: CGFloat = 24
    static let xxxl: CGFloat = 32
}

// MARK: - Corner Radius
struct CornerRadius {
    static let small: CGFloat = 8
    static let medium: CGFloat = 12
    static let large: CGFloat = 16
    static let xlarge: CGFloat = 20
}

// MARK: - Shadow
extension View {
    func cardShadow() -> some View {
        self.shadow(color: Color.black.opacity(0.06), radius: 8, x: 0, y: 2)
    }

    func lightShadow() -> some View {
        self.shadow(color: Color.black.opacity(0.04), radius: 4, x: 0, y: 1)
    }
}
