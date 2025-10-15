//
//  Collection.swift
//  InsightSphere
//
//  Data models for collections
//

import Foundation

// MARK: - Collection Model
struct InsightCollection: Identifiable, Codable {
    let id: String
    let name: String
    let nameZh: String?
    let category: String
    let icon: String
    let insightCount: Int
    let isFeatured: Bool

    enum CodingKeys: String, CodingKey {
        case id
        case name
        case nameZh = "name_zh"
        case category
        case icon
        case insightCount = "insight_count"
        case isFeatured = "is_featured"
    }
}
