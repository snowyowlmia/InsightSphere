# InsightSphere iOS Development Plan

**Created**: 2025-10-15
**Status**: Ready to Start
**Backend**: ✅ Complete (Video URL → Transcript → Database)

---

## 项目背景

后端已经完成端到端集成：
- ✅ Transcript Service (Python, Port 8000)
- ✅ Backend API (TypeScript, Port 3000)
- ✅ PostgreSQL Database
- ✅ End-to-end测试通过

现在开始iOS应用开发，连接到已有的后端。

---

## iOS开发计划

### Phase 1: 项目搭建 (今天)

#### 1.1 创建 SwiftUI 项目
```bash
# 使用 Xcode 创建新项目
# Project Name: InsightSphere
# Interface: SwiftUI
# Language: Swift
# Organization Identifier: com.insightsphere
```

#### 1.2 项目结构
```
InsightSphere/
├── InsightSphereApp.swift       # App entry point
├── Models/
│   ├── Source.swift             # 数据源模型 (对应数据库 sources 表)
│   ├── Insight.swift            # 洞见模型 (对应 insights 表)
│   └── TranscriptResponse.swift # API响应模型
├── Services/
│   ├── APIClient.swift          # 网络请求客户端
│   └── InsightService.swift    # Insight生成服务
├── Views/
│   ├── Home/
│   │   ├── HomeView.swift       # 主页（URL输入）
│   │   └── URLInputView.swift  # URL输入组件
│   ├── Insights/
│   │   └── InsightDetailView.swift # 渐进式披露详情页
│   └── Components/
│       └── LoadingView.swift    # 加载动画
└── Utils/
    └── AppColors.swift          # Morandi Blue 配色

系统
```

---

### Phase 2: 核心功能实现 (第1-2天)

#### 2.1 API Client 实现

**目标**: 连接到后端 API (localhost:3000)

**功能**:
```swift
class InsightService {
    let baseURL = "http://localhost:3000/api"

    // 生成 insight（包含transcript获取）
    func generateInsight(url: String) async throws -> InsightResponse

    // 检查缓存
    func checkCache(url: String) async throws -> CacheCheckResponse

    // 获取统计信息
    func getStats() async throws -> StatsResponse
}
```

#### 2.2 HomeView 实现

**UI元素**:
- 顶部标题 "InsightSphere" (Morandi Blue)
- URL输入框 (支持粘贴YouTube链接)
- "生成洞见" 按钮
- 加载状态 (处理中/已缓存提示)

**交互流程**:
```
用户粘贴URL
   ↓
点击"生成洞见"
   ↓
显示加载动画 ("正在获取转录文本...")
   ↓
调用 POST /api/insights/generate
   ↓
如果cached=true → 立即显示结果 (1-2秒)
如果cached=false → 显示进度 ("正在转录，预计30-120秒...")
   ↓
导航到 Insight详情页 (当前仅显示transcript文本)
```

#### 2.3 基础数据模型

```swift
struct Source: Codable {
    let id: String
    let url: String
    let transcriptText: String
    let transcriptSource: String  // "youtube_manual" | "whisper" | "azure_speech"
    let cost: Double
}

struct InsightResponse: Codable {
    let success: Bool
    let cached: Bool
    let sourceId: String
    let transcript: TranscriptInfo
}

struct TranscriptInfo: Codable {
    let length: Int
    let source: String
    let language: String?
    let cost: Double
}
```

---

### Phase 3: 集成Claude生成洞见 (第3-4天)

#### 3.1 后端添加Claude集成

**Backend新endpoint**:
```typescript
POST /api/insights/generate-full
  Body: { url: string }
  Steps:
    1. 获取transcript (已实现)
    2. 调用Claude API (使用 Prompt.md)
    3. 解析结构化输出
    4. 存储到 insights 表
    5. 返回完整洞见
```

#### 3.2 iOS实现渐进式披露

**InsightDetailView**: 3层可折叠结构
- Layer 1: Title + TLDR (默认展开)
- Layer 2: 4-6个核心洞见 (可展开/收起)
- Layer 3: 深度解读 (可展开/收起)

---

### Phase 4: UI/UX 打磨 (第5-6天)

#### 4.1 应用 Morandi Blue 设计系统
```swift
struct AppColors {
    static let primary = Color(hex: "#34C3EB")
    static let primaryDark = Color(hex: "#1A9AC7")
    static let backgroundLight = Color(hex: "#F0F8FC")
    // ... (参考 CLAUDE.md)
}
```

#### 4.2 动画优化
- URL输入框聚焦动画
- 生成按钮按下效果
- 加载进度条
- Layer展开/收起动画

#### 4.3 错误处理
- 无效URL提示
- 网络错误友好提示
- Transcript服务失败降级

---

## 近期目标 (今天-明天)

### ✅ 今天完成
1. **创建 Xcode 项目**
   - 配置 SwiftUI + iOS 17
   - 添加基础项目结构

2. **实现 APIClient**
   - URLSession 网络请求
   - 连接到 localhost:3000
   - 测试 POST /api/insights/generate

3. **实现 HomeView**
   - URL输入框 + 按钮
   - 调用 API
   - 显示加载状态

4. **测试端到端流程**
   - iOS输入URL → Backend → Transcript Service → Database
   - 验证缓存工作正常

### 📅 明天完成
1. **显示Transcript详情**
   - 创建简单的详情页
   - 显示transcript文本
   - 显示来源 (YouTube手动/自动/Whisper)

2. **优化加载体验**
   - 添加进度提示
   - 区分cached vs processing
   - 添加取消按钮

---

## 技术细节

### 网络请求示例

```swift
struct InsightService {
    func generateInsight(url: String) async throws -> InsightResponse {
        let endpoint = URL(string: "http://localhost:3000/api/insights/generate")!
        var request = URLRequest(url: endpoint)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")

        let body = ["url": url]
        request.httpBody = try JSONEncoder().encode(body)

        let (data, response) = try await URLSession.shared.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse,
              httpResponse.statusCode == 200 else {
            throw APIError.requestFailed
        }

        return try JSONDecoder().decode(InsightResponse.self, from: data)
    }
}
```

### iOS Simulator 连接 localhost

由于iOS模拟器可以访问Mac的localhost，所以:
- Backend: `http://localhost:3000`
- Transcript Service: `http://localhost:8000`

都可以直接使用，无需额外配置。

---

## 下一步行动

1. **立即开始**: 使用Xcode创建SwiftUI项目
2. **参考设计**: 查看 `samplepages/4mainpage.html` 的布局
3. **参考配色**: 使用 CLAUDE.md 中的 Morandi Blue 设计系统
4. **测试URL**: `https://www.youtube.com/watch?v=jMfuV-m-R_w` (已在数据库中缓存)

---

## 成功标准

### MVP (第1周结束)
- [ ] 用户可以在iOS输入YouTube URL
- [ ] 点击按钮后显示加载状态
- [ ] 成功获取transcript并显示
- [ ] 缓存功能工作正常（第二次请求秒回）

### Beta (第2周结束)
- [ ] 完整3层渐进式披露
- [ ] Claude生成的洞见内容
- [ ] Morandi Blue设计系统应用
- [ ] 流畅的动画效果

---

**准备好了吗？让我们开始创建iOS项目！🚀**
