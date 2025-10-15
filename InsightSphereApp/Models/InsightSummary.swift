//
//  InsightSummary.swift
//  InsightSphere
//
//  Lightweight insight model for lists (history, favorites)
//

import Foundation

struct InsightSummary: Identifiable, Codable {
    let id: String
    let title: String
    let tldr: String
    let thumbnailUrl: String?
    let channelName: String
    let category: String
    let createdAt: Date

    enum CodingKeys: String, CodingKey {
        case id
        case title
        case tldr
        case thumbnailUrl = "thumbnail_url"
        case channelName = "channel_name"
        case category
        case createdAt = "created_at"
    }
}
