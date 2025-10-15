//
//  Insight.swift
//  InsightSphere
//
//  Data models for insights and content
//

import Foundation
import SwiftUI

// MARK: - Main Insight Model
struct Insight: Identifiable, Codable {
    let id: String
    let category: String
    let title: String
    let tldr: String
    let readTime: String
    let deepDiveTime: String
    let coreInsights: [CoreInsight]
    let deepDive: DeepDiveContent
    let metadata: PodcastMetadata
}

// MARK: - Core Insight (Layer 2)
struct CoreInsight: Identifiable, Codable {
    let id: String
    let emoji: String
    let title: String
    let preview: String
    let expandedContent: ExpandedContent
}

// MARK: - Expanded Content (Rich formatting)
struct ExpandedContent: Codable {
    let paragraphs: [ContentBlock]
}

enum ContentBlock: Codable {
    case text(String)
    case list(items: [String])
    case callout(type: CalloutType, title: String?, content: String)
    case table(headers: [String], rows: [[String]])
    case quote(String)
    case grid(items: [GridItem])

    enum CodingKeys: String, CodingKey {
        case type, content, items, title, calloutType, headers, rows, quote, gridItems
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let type = try container.decode(String.self, forKey: .type)

        switch type {
        case "text":
            let content = try container.decode(String.self, forKey: .content)
            self = .text(content)
        case "list":
            let items = try container.decode([String].self, forKey: .items)
            self = .list(items: items)
        case "callout":
            let calloutType = try container.decode(CalloutType.self, forKey: .calloutType)
            let title = try container.decodeIfPresent(String.self, forKey: .title)
            let content = try container.decode(String.self, forKey: .content)
            self = .callout(type: calloutType, title: title, content: content)
        case "table":
            let headers = try container.decode([String].self, forKey: .headers)
            let rows = try container.decode([[String]].self, forKey: .rows)
            self = .table(headers: headers, rows: rows)
        case "quote":
            let quote = try container.decode(String.self, forKey: .quote)
            self = .quote(quote)
        case "grid":
            let items = try container.decode([GridItem].self, forKey: .gridItems)
            self = .grid(items: items)
        default:
            throw DecodingError.dataCorrupted(
                DecodingError.Context(codingPath: decoder.codingPath, debugDescription: "Unknown content block type")
            )
        }
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)

        switch self {
        case .text(let content):
            try container.encode("text", forKey: .type)
            try container.encode(content, forKey: .content)
        case .list(let items):
            try container.encode("list", forKey: .type)
            try container.encode(items, forKey: .items)
        case .callout(let calloutType, let title, let content):
            try container.encode("callout", forKey: .type)
            try container.encode(calloutType, forKey: .calloutType)
            try container.encodeIfPresent(title, forKey: .title)
            try container.encode(content, forKey: .content)
        case .table(let headers, let rows):
            try container.encode("table", forKey: .type)
            try container.encode(headers, forKey: .headers)
            try container.encode(rows, forKey: .rows)
        case .quote(let quote):
            try container.encode("quote", forKey: .type)
            try container.encode(quote, forKey: .quote)
        case .grid(let items):
            try container.encode("grid", forKey: .type)
            try container.encode(items, forKey: .gridItems)
        }
    }
}

struct GridItem: Codable {
    let title: String
    let content: String
    let color: String
}

enum CalloutType: String, Codable {
    case info      // Blue
    case warning   // Yellow
    case success   // Green
    case error     // Red
    case special   // Purple
}

// MARK: - Deep Dive Content (Layer 3)
struct DeepDiveContent: Codable {
    let sections: [DeepDiveSection]
}

struct DeepDiveSection: Identifiable, Codable {
    let id: String
    let heading: String?
    let content: [ContentBlock]
}

// MARK: - Metadata
struct PodcastMetadata: Codable {
    let podcast: String
    let guest: String
    let duration: String
    let published: String
    let link: String
}

// MARK: - Theme Colors
extension Color {
    static let morandiBlue = Color(hex: "7DB0C8")
    static let textPrimary = Color(hex: "1D1D1F")
    static let textSecondary = Color(hex: "6E6E73")
    static let backgroundLight = Color(hex: "F7F9FB")

    // Callout colors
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
