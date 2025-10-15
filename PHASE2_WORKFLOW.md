# Phase 2 工作流程 - 内容生成与转换

## 📋 已有资源

### Transcript 文件（11个）
1. Sam Altman on Sora, Energy, and Building an AI Empire
2. Is AI Slowing Down? Nathan Labenz Says We're Asking the Wrong Question
3. Will LLMs Get Us To AGI?
4. Opendoor CEO: Building the Amazon for Homes
5. The Lawyerly Society vs. The Engineering State
6. From Vibe Coding to Vibe Researching (OpenAI's Mark Chen and Jakub Pachocki)
7. How I use LLMs
8. Deep Dive into LLMs like ChatGPT
9. Let's reproduce GPT-2 (124M)
10. [1hr Talk] Intro to Large Language Models
11. Let's build the GPT Tokenizer

---

## 🔄 内容生成流程

### Step 1: 使用 Claude 生成结构化内容

对于每个 transcript：

1. **打开 Claude.ai 或使用 API**
2. **复制完整的 Prompt.md 模板**
3. **在模板末尾添加 transcript 内容**
4. **生成输出并保存**

示例命令结构：
```markdown
[Prompt.md 的完整内容]

现在请处理以下逐字稿：

[粘贴 transcript 内容]
```

5. **保存输出到 `Generated/` 目录**
   - 文件命名: `generated_sam_altman.json` 或 `.md`

---

### Step 2: 转换为 SwiftUI 格式

生成的内容需要转换为 SwiftUI 的 `ContentBlock` 格式：

#### React/HTML → SwiftUI 映射关系

| React/HTML Element | SwiftUI ContentBlock |
|-------------------|---------------------|
| `<p>文本</p>` | `.text("文本")` |
| `<ul><li>项目</li></ul>` | `.list(items: ["项目"])` |
| `<div className="callout-info">` | `.callout(type: .info, title: nil, content: "...")` |
| `<table>` | `.table(headers: [...], rows: [[...]])` |
| `<blockquote>` | `.quote("引用文本")` |
| `<div className="grid">` | `.grid(items: [GridItem(...)])` |

#### Callout 类型映射

| React className | SwiftUI CalloutType |
|----------------|-------------------|
| `bg-blue-50 border-blue-500` | `.info` |
| `bg-yellow-50 border-yellow-500` | `.warning` |
| `bg-green-50 border-green-500` | `.success` |
| `bg-red-50 border-red-500` | `.error` |
| `bg-purple-50 border-purple-500` | `.special` |

---

### Step 3: 添加到 StaticInsights.swift

```swift
// 在 StaticInsights.swift 中添加新洞见

let samAltmanInsight = Insight(
    id: UUID().uuidString,
    title: "Sam Altman：OpenAI的垂直整合战略",
    category: "AI & Leadership",
    tldr: "Sam Altman解释为什么OpenAI从反对垂直整合转向全栈策略...",
    readTime: "90秒",
    deepDiveTime: "5分钟",
    publishedDate: Date(),
    sourceType: "Podcast",
    sourceURL: "原始URL",
    layer2Insights: [
        InsightItem(
            emoji: "🏗️",
            title: "从反对到拥抱垂直整合",
            preview: "Sam坦承曾反对垂直整合，现在认为自己当时错了...",
            content: [
                .text("详细内容..."),
                .callout(type: .info, title: "核心洞察", content: "...")
            ]
        ),
        // ... 更多洞见
    ],
    layer3Content: [
        .text("# OpenAI的四合一战略"),
        .text("Sam Altman将OpenAI描述为四个公司的组合..."),
        // ... 深度内容
    ],
    metadata: InsightMetadata(
        podcast: "The Z Podcast",
        guest: "Sam Altman",
        duration: "45分钟",
        published: "2025年2月",
        link: "podcast-url"
    )
)

// 添加到数组
static let allInsights: [Insight] = [
    julieZhuoInsight,
    a16zInsight,
    samAltmanInsight,  // 新增
    // ... 更多
]
```

---

## 🎯 Phase 2 目标

### 短期目标（本周）
- [ ] 使用 Claude 为 3-5 个 transcript 生成结构化内容
- [ ] 手动转换 2 个到 SwiftUI 格式
- [ ] 验证内容质量达到 `9prefered.txt` 标准

### 中期目标（2周内）
- [ ] 完成所有 11 个 transcript 的内容生成
- [ ] 转换所有内容到 SwiftUI
- [ ] 更新 iOS 应用显示 10+ 个洞见
- [ ] 实现列表视图和搜索功能

---

## 📝 质量检查清单

每个生成的洞见必须包含：

### Layer 1 (标题区)
- [ ] 吸引人的标题（30字内）
- [ ] 清晰的 TL;DR（50-80字）
- [ ] 准确的分类标签
- [ ] 完整的元信息

### Layer 2 (核心洞察)
- [ ] 4-6 个核心洞见
- [ ] 每个有合适的 emoji
- [ ] 预览文本引发好奇（30-50字）
- [ ] 展开内容有具体案例（150-300字）

### Layer 3 (深度解读)
- [ ] 800-1200 字完整文章
- [ ] 清晰的小标题结构
- [ ] 至少 2 个彩色标注框
- [ ] 至少 1 个表格或对比
- [ ] 引用金句用特殊样式

---

## 🚀 快速开始

### 立即行动（选一个 transcript 开始）

推荐从这个开始（最精彩）：
```bash
/Users/yululiu/Documents/InsightSphere/Transcript/NoteGPT_Sam Altman on Sora, Energy, and Building an AI Empire.txt
```

1. **打开 Claude.ai**
2. **新建对话**
3. **复制 Prompt.md 全部内容**
4. **添加上面的 transcript 内容**
5. **让 Claude 生成**
6. **保存输出**

### 验证生成质量

对比 `9prefered.txt` 检查：
- 是否有 5 个完整的核心洞见？
- 深度解读是否有 800+ 字？
- 是否有具体案例和数据？
- 是否使用了视觉元素（表格、标注框）？

---

## 💡 提示

1. **批量生成**: 可以一次性处理 2-3 个 transcript，但要确保质量
2. **迭代优化**: 如果第一次生成质量不够，可以要求 Claude 重新生成某个部分
3. **保持一致**: 确保所有生成的内容风格一致
4. **及时保存**: 每生成一个就保存到 `Generated/` 目录

---

## 📂 建议的目录结构

```
InsightSphere/
├── Transcript/              # 原始转录（已有）
│   ├── NoteGPT_Sam Altman...txt
│   └── ...
├── Generated/              # AI 生成的结构化内容（待创建）
│   ├── sam_altman.json
│   ├── nathan_labenz.json
│   └── ...
├── InsightSphereApp/
│   └── Data/
│       └── StaticInsights.swift  # 最终 SwiftUI 数据（待更新）
```

下一步：让我为你生成第一个示例！
