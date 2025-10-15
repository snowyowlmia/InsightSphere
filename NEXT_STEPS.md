# 🚀 InsightSphere - 下一步行动清单

> **当前状态**: Phase 1 完成 ✅
> **下一目标**: Phase 2 - 完善 iOS 应用与扩展内容

---

## 🎯 本周目标（建议优先级）

### Option A: 快速验证内容质量 (推荐先做)
**目的**: 确保 AI 生成的内容达到标准再投入大量开发

#### 今天就可以开始：

1. **准备 3 个新播客转录**
   - [ ] 选择 3 个优质播客剧集（英文或中文）
   - [ ] 获取转录文本（可用 Whisper、或手动复制字幕）
   - [ ] 保存为 `transcripts/podcast_1.txt` 等

2. **使用 Prompt.md 生成内容**
   - [ ] 打开 `Prompt.md`
   - [ ] 在 Claude.ai 或 API 中使用该提示词
   - [ ] 为每个转录生成结构化洞见
   - [ ] 保存输出为 `generated/insight_1.json`

3. **质量验证**
   - [ ] 对比 `9prefered.txt` 的质量
   - [ ] 检查是否符合 3 层结构
   - [ ] 记录需要改进的地方
   - [ ] 迭代优化 `Prompt.md`

**验收**: 3 个内容达到 `9prefered.txt` 80% 的质量

---

### Option B: 完善 iOS 应用功能
**目的**: 打造一个完整的静态原型应用

#### 本周任务：
1. **扩展静态数据**
   - [ ] 将 `web-preview.html` 中的 2 个示例完整迁移到 SwiftUI
   - [ ] 在 `StaticInsights.swift` 中添加数据
   - [ ] 测试在真机上运行

2. **实现列表视图**
   ```swift
   // 创建 InsightListView.swift
   - [ ] 显示所有洞见的卡片
   - [ ] 点击进入 InsightDetailView
   - [ ] 添加搜索栏
   ```

3. **添加收藏功能**
   ```swift
   // 创建 FavoritesManager.swift
   - [ ] UserDefaults 保存收藏 ID
   - [ ] 收藏按钮切换状态
   - [ ] 收藏列表视图
   ```

**验收**: iOS 应用可以浏览 2 个完整示例 + 收藏功能

---

### Option C: 搭建后端基础
**目的**: 为动态内容做准备（仅在你熟悉后端开发时推荐）

#### 本周任务：
1. **设置项目**
   ```bash
   # 创建后端目录
   mkdir backend && cd backend
   npm init -y
   npm install express pg dotenv
   ```

2. **创建基础 API**
   - [ ] `server.js` - Express 服务器
   - [ ] `routes/insights.js` - GET /api/insights
   - [ ] `db/schema.sql` - 数据库表结构
   - [ ] `db/seed.sql` - 导入 2 个示例数据

3. **连接 iOS 应用**
   - [ ] 创建 `APIClient.swift`
   - [ ] 测试从本地后端加载数据

**验收**: iOS 应用可以从本地 API 加载数据

---

## 📋 推荐路径（按顺序）

```
Week 1-2: Option A (内容质量验证)
  ↓ 确认内容生成流程可行
Week 3-4: Option B (完善 iOS 应用)
  ↓ 有一个完整的静态应用
Week 5-8: Option C (后端 + AI 管道)
  ↓ 动态内容生成
Week 9-10: 双语 + 发布
```

---

## 🛠 开发环境检查

### 必需工具
- [ ] **Xcode 15+** - 打开 `InsightSphereApp.xcodeproj` 能运行
- [ ] **Claude API 访问** - 用于内容生成
- [ ] **文本编辑器** - VSCode 或其他

### 可选工具（后端阶段需要）
- [ ] **Node.js 18+** 或 **Python 3.11+**
- [ ] **PostgreSQL 15+**
- [ ] **Postman** - 测试 API

---

## 📚 关键文件快速参考

| 文件 | 用途 | 何时使用 |
|------|------|---------|
| `PRD.md` | 完整产品需求 | 需要了解全局时 |
| `Prompt.md` ⭐ | AI 内容生成模板 | **每次生成内容时必读** |
| `9prefered.txt` | 内容质量标杆 | 验证生成内容质量时 |
| `web-preview.html` | 交互原型 | 需要快速演示时 |
| `PROJECT_ROADMAP.md` | 完整路线图 | 规划长期任务时 |
| `InsightSphereApp/` | iOS 应用代码 | 开发 iOS 功能时 |

---

## 💡 快速开始命令

### 运行 Web 原型
```bash
open /Users/yululiu/Documents/InsightSphere/web-preview.html
```

### 运行 iOS 应用
```bash
cd /Users/yululiu/Documents/InsightSphere/InsightSphereApp
open InsightSphereApp.xcodeproj
# 在 Xcode 中选择模拟器或真机，点击 Run (⌘R)
```

### 生成新内容（使用 Claude）
```markdown
1. 打开 Prompt.md
2. 复制整个提示词
3. 访问 claude.ai
4. 粘贴提示词 + 你的播客转录
5. 保存生成的 JSON 输出
```

---

## ❓ 决策点

在开始之前，请回答这些问题：

1. **优先级**:
   - [ ] 我想先验证内容质量（Option A）
   - [ ] 我想先完善 iOS 应用（Option B）
   - [ ] 我想全栈开发（Option A + B + C 并行）

2. **时间投入**:
   - [ ] 每周 5-10 小时（业余项目）
   - [ ] 每周 20-40 小时（全职）

3. **技能现状**:
   - [ ] 我熟悉 Swift/SwiftUI
   - [ ] 我熟悉后端开发
   - [ ] 我熟悉 AI/提示词工程
   - [ ] 我需要学习以上技能

**建议**:
- 如果是第一次做 iOS + AI 项目 → 先做 Option A（1-2周）再做 Option B（2-3周）
- 如果有经验 → 可以 A + B 并行

---

## 🎉 第一个里程碑目标

**目标**: 2 周内完成一个可演示的 iOS 应用

### 包含：
- ✅ 5-10 个高质量洞见
- ✅ 流畅的 3 层展开交互
- ✅ 收藏功能
- ✅ 美观的 UI（Morandi 蓝配色）

### 可以演示给：
- 潜在用户（获取反馈）
- 投资人（如果需要融资）
- TestFlight 测试用户

---

## 📞 需要帮助时

如果遇到问题，可以问我：
- "如何将 web-preview.html 的数据转换为 SwiftUI 格式？"
- "如何优化 Prompt.md 以生成更好的内容？"
- "如何设置 PostgreSQL 数据库？"
- "如何实现 [具体功能]？"

---

**下一步**: 选择 Option A、B 或 C，开始执行！🚀

**提示**: 建议先快速浏览 `PROJECT_ROADMAP.md` 了解全局，再回到这个文件执行具体任务。
