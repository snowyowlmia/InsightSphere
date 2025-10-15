//
//  CalloutView.swift
//  InsightSphere
//
//  Colored callout boxes for highlighting content
//

import SwiftUI

struct CalloutView: View {
    let type: CalloutType
    let title: String?
    let content: String

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            if let title = title {
                Text(title)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(textColor)
            }

            Text(parseMarkdown(content))
                .font(.system(size: 13))
                .foregroundColor(textColor)
                .lineSpacing(4)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .background(backgroundColor)
        .overlay(
            Rectangle()
                .fill(borderColor)
                .frame(width: 4),
            alignment: .leading
        )
        .cornerRadius(8)
    }

    private var backgroundColor: Color {
        switch type {
        case .info:
            return Color.calloutBlue
        case .warning:
            return Color.calloutYellow
        case .success:
            return Color.calloutGreen
        case .error:
            return Color.calloutRed
        case .special:
            return Color.calloutPurple
        }
    }

    private var borderColor: Color {
        switch type {
        case .info:
            return Color.calloutBlueBorder
        case .warning:
            return Color.calloutYellowBorder
        case .success:
            return Color.calloutGreenBorder
        case .error:
            return Color.calloutRedBorder
        case .special:
            return Color.calloutPurpleBorder
        }
    }

    private var textColor: Color {
        switch type {
        case .info:
            return Color(hex: "1E40AF")
        case .warning:
            return Color(hex: "92400E")
        case .success:
            return Color(hex: "065F46")
        case .error:
            return Color(hex: "991B1B")
        case .special:
            return Color(hex: "5B21B6")
        }
    }

    // Simple markdown parser for bold text
    private func parseMarkdown(_ text: String) -> AttributedString {
        var attributedString = AttributedString(text)

        // Handle **bold** text
        let boldPattern = "\\*\\*(.+?)\\*\\*"
        if let regex = try? NSRegularExpression(pattern: boldPattern) {
            let range = NSRange(text.startIndex..., in: text)
            let matches = regex.matches(in: text, range: range)

            for match in matches.reversed() {
                if let range = Range(match.range(at: 1), in: text) {
                    let boldText = String(text[range])
                    if let attrRange = Range(match.range, in: text) {
                        // Remove the ** markers and apply bold
                        var boldAttr = AttributedString(boldText)
                        boldAttr.font = .system(size: 13, weight: .bold)

                        let start = attributedString.index(attributedString.startIndex, offsetByCharacters: match.range.location)
                        let end = attributedString.index(start, offsetByCharacters: match.range.length)

                        attributedString.replaceSubrange(start..<end, with: boldAttr)
                    }
                }
            }
        }

        return attributedString
    }
}

#Preview {
    VStack(spacing: 16) {
        CalloutView(
            type: .info,
            title: "核心洞察",
            content: "这是一个**蓝色信息框**的示例，用于显示重要信息。"
        )

        CalloutView(
            type: .warning,
            title: "注意",
            content: "这是一个**黄色警告框**，提醒用户注意事项。"
        )

        CalloutView(
            type: .success,
            title: "成功案例",
            content: "这是一个**绿色成功框**，展示成功的做法。"
        )

        CalloutView(
            type: .error,
            title: nil,
            content: "这是一个**红色错误框**，警示问题或反面案例。"
        )

        CalloutView(
            type: .special,
            title: "特殊技能",
            content: "这是一个**紫色特殊框**，用于高亮特别重要的内容。"
        )
    }
    .padding()
}
