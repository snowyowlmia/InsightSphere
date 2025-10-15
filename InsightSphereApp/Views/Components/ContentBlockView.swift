//
//  ContentBlockView.swift
//  InsightSphere
//
//  Renders different types of content blocks (text, lists, tables, etc.)
//

import SwiftUI

struct ContentBlockView: View {
    let block: ContentBlock

    var body: some View {
        Group {
            switch block {
            case .text(let content):
                TextBlockView(content: content)

            case .list(let items):
                ListBlockView(items: items)

            case .callout(let type, let title, let content):
                CalloutView(type: type, title: title, content: content)

            case .table(let headers, let rows):
                TableBlockView(headers: headers, rows: rows)

            case .quote(let text):
                QuoteBlockView(text: text)

            case .grid(let items):
                GridBlockView(items: items)
            }
        }
    }
}

// MARK: - Text Block
struct TextBlockView: View {
    let content: String

    var body: some View {
        Text(parseMarkdown(content))
            .font(.system(size: 14))
            .foregroundColor(.textPrimary)
            .lineSpacing(4)
            .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func parseMarkdown(_ text: String) -> AttributedString {
        var attributedString = AttributedString(text)

        // Handle **bold** text
        let boldPattern = "\\*\\*(.+?)\\*\\*"
        if let regex = try? NSRegularExpression(pattern: boldPattern) {
            let nsString = text as NSString
            let range = NSRange(location: 0, length: nsString.length)
            let matches = regex.matches(in: text, range: range)

            for match in matches.reversed() {
                if match.numberOfRanges > 1 {
                    let matchRange = match.range(at: 1)
                    let boldText = nsString.substring(with: matchRange)

                    var boldAttr = AttributedString(boldText)
                    boldAttr.font = .system(size: 14, weight: .bold)

                    let fullRange = match.range(at: 0)
                    let start = attributedString.index(attributedString.startIndex, offsetByCharacters: fullRange.location)
                    let end = attributedString.index(start, offsetByCharacters: fullRange.length)

                    attributedString.replaceSubrange(start..<end, with: boldAttr)
                }
            }
        }

        return attributedString
    }
}

// MARK: - List Block
struct ListBlockView: View {
    let items: [String]

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            ForEach(Array(items.enumerated()), id: \.offset) { index, item in
                HStack(alignment: .top, spacing: 8) {
                    Text("•")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(.morandiBlue)

                    Text(parseMarkdown(item))
                        .font(.system(size: 13))
                        .foregroundColor(.textPrimary)
                        .lineSpacing(3)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func parseMarkdown(_ text: String) -> AttributedString {
        var attributedString = AttributedString(text)

        let boldPattern = "\\*\\*(.+?)\\*\\*"
        if let regex = try? NSRegularExpression(pattern: boldPattern) {
            let nsString = text as NSString
            let range = NSRange(location: 0, length: nsString.length)
            let matches = regex.matches(in: text, range: range)

            for match in matches.reversed() {
                if match.numberOfRanges > 1 {
                    let matchRange = match.range(at: 1)
                    let boldText = nsString.substring(with: matchRange)

                    var boldAttr = AttributedString(boldText)
                    boldAttr.font = .system(size: 13, weight: .bold)

                    let fullRange = match.range(at: 0)
                    let start = attributedString.index(attributedString.startIndex, offsetByCharacters: fullRange.location)
                    let end = attributedString.index(start, offsetByCharacters: fullRange.length)

                    attributedString.replaceSubrange(start..<end, with: boldAttr)
                }
            }
        }

        return attributedString
    }
}

// MARK: - Table Block
struct TableBlockView: View {
    let headers: [String]
    let rows: [[String]]

    var body: some View {
        VStack(spacing: 0) {
            // Header row
            HStack(spacing: 0) {
                ForEach(headers, id: \.self) { header in
                    Text(header)
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(.textPrimary)
                        .padding(8)
                        .frame(maxWidth: .infinity)
                        .background(Color.gray.opacity(0.1))
                }
            }

            // Data rows
            ForEach(Array(rows.enumerated()), id: \.offset) { index, row in
                HStack(spacing: 0) {
                    ForEach(row, id: \.self) { cell in
                        Text(parseMarkdown(cell))
                            .font(.system(size: 12))
                            .foregroundColor(.textPrimary)
                            .padding(8)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(index % 2 == 0 ? Color.clear : Color.gray.opacity(0.05))
                    }
                }
                .overlay(
                    Rectangle()
                        .stroke(Color.gray.opacity(0.2), lineWidth: 0.5)
                )
            }
        }
        .cornerRadius(8)
        .overlay(
            RoundedRectangle(cornerRadius: 8)
                .stroke(Color.gray.opacity(0.3), lineWidth: 1)
        )
    }

    private func parseMarkdown(_ text: String) -> AttributedString {
        var attributedString = AttributedString(text)

        let boldPattern = "\\*\\*(.+?)\\*\\*"
        if let regex = try? NSRegularExpression(pattern: boldPattern) {
            let nsString = text as NSString
            let range = NSRange(location: 0, length: nsString.length)
            let matches = regex.matches(in: text, range: range)

            for match in matches.reversed() {
                if match.numberOfRanges > 1 {
                    let matchRange = match.range(at: 1)
                    let boldText = nsString.substring(with: matchRange)

                    var boldAttr = AttributedString(boldText)
                    boldAttr.font = .system(size: 12, weight: .bold)

                    let fullRange = match.range(at: 0)
                    let start = attributedString.index(attributedString.startIndex, offsetByCharacters: fullRange.location)
                    let end = attributedString.index(start, offsetByCharacters: fullRange.length)

                    attributedString.replaceSubrange(start..<end, with: boldAttr)
                }
            }
        }

        return attributedString
    }
}

// MARK: - Quote Block
struct QuoteBlockView: View {
    let text: String

    var body: some View {
        Text(text)
            .font(.system(size: 13, design: .serif))
            .italic()
            .foregroundColor(.textSecondary)
            .padding(.leading, 16)
            .padding(.vertical, 8)
            .frame(maxWidth: .infinity, alignment: .leading)
            .overlay(
                Rectangle()
                    .fill(Color.morandiBlue)
                    .frame(width: 3),
                alignment: .leading
            )
    }
}

// MARK: - Grid Block
struct GridBlockView: View {
    let items: [GridItem]

    var body: some View {
        VStack(spacing: 12) {
            ForEach(items, id: \.title) { item in
                VStack(alignment: .leading, spacing: 6) {
                    Text(item.title)
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(itemTextColor(for: item.color))

                    Text(item.content)
                        .font(.system(size: 12))
                        .foregroundColor(itemTextColor(for: item.color))
                        .lineSpacing(3)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(12)
                .background(itemBackgroundColor(for: item.color))
                .cornerRadius(8)
            }
        }
    }

    private func itemBackgroundColor(for color: String) -> Color {
        switch color {
        case "blue":
            return Color.calloutBlue
        case "green":
            return Color.calloutGreen
        case "purple":
            return Color.calloutPurple
        case "yellow":
            return Color.calloutYellow
        case "red":
            return Color.calloutRed
        default:
            return Color.gray.opacity(0.1)
        }
    }

    private func itemTextColor(for color: String) -> Color {
        switch color {
        case "blue":
            return Color(hex: "1E40AF")
        case "green":
            return Color(hex: "065F46")
        case "purple":
            return Color(hex: "5B21B6")
        case "yellow":
            return Color(hex: "92400E")
        case "red":
            return Color(hex: "991B1B")
        default:
            return .textPrimary
        }
    }
}

#Preview {
    ScrollView {
        VStack(alignment: .leading, spacing: 20) {
            ContentBlockView(block: .text("这是一段**粗体文本**的示例"))

            ContentBlockView(block: .list(items: [
                "第一个列表项",
                "**粗体**的第二项",
                "第三项内容"
            ]))

            ContentBlockView(block: .callout(
                type: .info,
                title: "提示",
                content: "这是一个**callout**框"
            ))

            ContentBlockView(block: .table(
                headers: ["方法", "结果"],
                rows: [
                    ["方法A", "结果1"],
                    ["方法B", "**结果2**"]
                ]
            ))

            ContentBlockView(block: .quote("这是一句引言"))

            ContentBlockView(block: .grid(items: [
                GridItem(title: "项目1", content: "内容1", color: "blue"),
                GridItem(title: "项目2", content: "内容2", color: "green")
            ]))
        }
        .padding()
    }
}
