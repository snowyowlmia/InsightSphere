# InsightSphere (洞见寰宇) - 项目执行路线图

## 📋 项目概览

**目标**: 构建一个AI驱动的iOS应用，通过三层渐进式披露(Progressive Disclosure)提供精炼的播客洞见

**核心特性**:
- 3层信息架构: 10秒扫描 → 90秒核心洞见 → 5分钟深度解读
- 主要语言: 中文，次要语言: 英文
- 设计风格: Morandi蓝 (#7DB0C8)，简洁优雅
- 目标设备: iPhone 17 Pro

**关键参考文档**:
- `PRD.md` - 完整产品需求文档
- `Prompt.md` - AI内容生成模板（核心！）
- `9prefered.txt` - 内容质量标杆
- `web-preview.html` - 当前可用的交互原型

---

## ✅ 已完成的工作 (Phase 0 & 1)

### Phase 0: 原型与修复
- [x] 创建 HTML/CSS/JS 交互式原型 (`web-preview.html`)
- [x] 实现完整的3层渐进式披露交互
- [x] 修复 JavaScript 语法错误（中文引号问题）
- [x] 修复 CSS 布局问题（`.content` vs `#content` 冲突）
- [x] 优化间距和字体大小
- [x] 恢复完整内容（从 `9prefered.txt`）:
  - Julie Zhuo: 5个完整洞见 + 900字深度解读
  - a16z: 4个完整洞见 + 完整深度解读

### Phase 1: iOS 应用基础架构
- [x] SwiftUI 项目结构 (`InsightSphereApp/`)
- [x] 数据模型设计:
  - `Insight.swift` - 核心数据模型
  - `ContentBlock` enum - 支持多种内容类型（text, list, callout, table, quote, grid）
  - `CalloutType` enum - 5种颜色编码的标注框
- [x] 静态数据:
  - `StaticInsights.swift` - 包含2个完整示例
- [x] UI 组件:
  - `CalloutView.swift` - 可重用标注框
  - `ContentBlockView.swift` - 内容块渲染器
  - `InsightDetailView.swift` - 主视图（3层披露）
  - `ContentView.swift` - Tab 导航
- [x] 文档:
  - `README.md`, `SETUP_GUIDE.md`, `PHASE1_COMPLETE.md`, `QUICK_START.md`

---

## 🚀 Phase 2: 完善 iOS 应用 (2-3周)

### 2.1 扩展静态数据集
**目标**: 提供 10-20 个精选洞见作为静态原型

#### 任务清单:
- [ ] 从 Transcript 文件夹有一些Sample txt里边是完整的transcript
- [ ] 转换为 SwiftUI 的 `ContentBlock` 格式
- [ ] 选择 8-18 个额外的播客/文章源（建议主题）:
例如（具体的请根据内容决定）
  - [ ] Lenny's Podcast - 3-4期（产品与增长）
  - [ ] a16z Podcast - 3-4期（AI与商业）
  - [ ] All-In Podcast - 2-3期（科技趋势）
  - [ ] Y Combinator - 2-3期（创业）
  - [ ] 潜在中文源：得到、小宇宙热门播客
- [ ] 对每个源使用 `Prompt.md` 模板生成结构化内容
- [ ] 在 `StaticInsights.swift` 中添加所有内容

**验收标准**:
- 10-20 个完整的 Insight 对象
- 每个都包含完整的 3 层内容
- 所有内容符合 `9prefered.txt` 的质量标准

---

### 2.2 完善 UI/UX
**目标**: 打磨用户体验，匹配 PRD 设计规范

#### 任务清单:
- [ ] **导航增强**:
  - [ ] 实现首页列表视图（显示所有洞见的 Layer 1）
  - [ ] 添加搜索功能
  - [ ] 添加分类筛选（Product, Business, Leadership, AI 等）
  - [ ] 添加收藏功能

- [ ] **动画优化**:
  - [ ] Layer 2 展开/收起的流畅动画
  - [ ] Layer 3 展开/收起的流畅动画
  - [ ] Tab 切换动画
  - [ ] 加载状态动画

- [ ] **视觉增强**:
  - [ ] 实现 Morandi 蓝配色系统
  - [ ] 添加深色模式支持
  - [ ] 优化字体层级（SF Pro Display/Text）
  - [ ] 添加品牌标识和图标

- [ ] **阅读体验**:
  - [ ] 添加阅读进度指示器
  - [ ] 实现「阅读时间」估算显示
  - [ ] 添加字体大小调节
  - [ ] 添加分享功能（iOS 原生分享表单）

**验收标准**:
- 流畅的动画（60fps）
- 符合 iOS Human Interface Guidelines
- 用户可以在 10 秒内找到感兴趣的内容

---

### 2.3 本地持久化
**目标**: 保存用户偏好和阅读历史

#### 任务清单:
- [ ] 实现 UserDefaults 存储:
  - [ ] 收藏的洞见 ID 列表
  - [ ] 阅读历史
  - [ ] 用户偏好设置（字体大小、深色模式）

- [ ] 实现阅读历史视图:
  - [ ] 显示最近阅读的洞见
  - [ ] 显示阅读进度（哪些层级已展开）

- [ ] 实现收藏功能:
  - [ ] 收藏列表视图
  - [ ] 一键添加/移除收藏

**验收标准**:
- 应用重启后保留用户数据
- 收藏和历史功能完全正常

---

## 🔧 Phase 3: 后端与自动化内容管道 (3-4周)

### 3.1 后端架构设计

#### 任务清单:
- [ ] **技术栈选择**:
  - [ ] 决定后端框架（建议: Node.js + Express 或 Python + FastAPI）
  - [ ] 决定数据库（建议: PostgreSQL + pgvector 用于语义搜索）
  - [ ] 决定托管平台（建议: Railway, Render, 或 AWS）

- [ ] **API 设计**:
  - [ ] `GET /api/insights` - 获取洞见列表（支持分页、筛选）
  - [ ] `GET /api/insights/:id` - 获取单个洞见详情
  - [ ] `GET /api/categories` - 获取分类列表
  - [ ] `POST /api/user/favorites` - 添加收藏
  - [ ] `DELETE /api/user/favorites/:id` - 移除收藏
  - [ ] `GET /api/user/history` - 获取阅读历史

- [ ] **数据库模式设计**:
  ```sql
  -- insights 表
  id, title, category, tldr, read_time,
  source_type, source_url, published_date,
  layer2_insights (JSON), layer3_content (JSON),
  embedding (vector), created_at, updated_at

  -- users 表
  id, device_id, preferences (JSON), created_at

  -- favorites 表
  user_id, insight_id, created_at

  -- read_history 表
  user_id, insight_id, layers_opened (ARRAY), created_at
  ```

**验收标准**:
- API 文档完整
- 数据库关系清晰
- 支持水平扩展

---

### 3.2 AI 内容生成管道

#### 任务清单:
- [ ] **转录处理**:
  - [ ] 集成 Whisper API（音频 → 文本）
  - [ ] 支持上传 MP3/M4A 文件
  - [ ] 支持 YouTube/播客平台 URL 直接转录

- [ ] **内容生成**:
  - [ ] 使用 `Prompt.md` 模板调用 Claude API
  - [ ] 实现结构化输出解析（JSON 格式）
  - [ ] 验证生成的内容符合 3 层结构
  - [ ] 生成标题和 TL;DR

- [ ] **内容审核**:
  - [ ] 人工审核队列（初期）
  - [ ] 自动质量检查（字数、结构完整性）
  - [ ] 编辑界面（修改生成的内容）

- [ ] **管道自动化**:
  - [ ] 监控 RSS feeds（播客更新）
  - [ ] 自动转录新剧集
  - [ ] 自动生成洞见
  - [ ] 自动发布（审核后）

**验收标准**:
- 端到端处理时间 < 30分钟
- 生成的内容质量达到 `9prefered.txt` 标准的 80%
- 支持每天处理 10+ 个播客剧集

---

### 3.3 iOS 应用连接后端

#### 任务清单:
- [ ] **网络层**:
  - [ ] 创建 `APIClient.swift`
  - [ ] 实现所有 API 调用
  - [ ] 添加错误处理和重试逻辑
  - [ ] 实现缓存策略

- [ ] **数据同步**:
  - [ ] 替换 `StaticInsights.swift` 为动态数据加载
  - [ ] 实现下拉刷新
  - [ ] 实现离线模式（缓存已读内容）
  - [ ] 实现后台同步

- [ ] **用户认证** (可选，取决于 PRD):
  - [ ] 设备 ID 识别（匿名）
  - [ ] 或 Sign in with Apple

**验收标准**:
- 应用可以从后端加载数据
- 离线模式正常工作
- 网络错误有友好提示

---

## 🌍 Phase 4: 双语支持与云部署 (2-3周)

### 4.1 国际化 (i18n)

#### 任务清单:
- [ ] **iOS 应用本地化**:
  - [ ] 使用 SwiftUI `.localizable` strings
  - [ ] 创建 `zh-Hans.lproj` 和 `en.lproj`
  - [ ] 翻译所有 UI 字符串
  - [ ] 添加语言切换设置

- [ ] **内容双语化**:
  - [ ] 修改数据模型支持多语言字段
  - [ ] 对每个洞见生成英文版本（或中文版本）
  - [ ] API 支持 `?lang=zh` 参数

**验收标准**:
- 应用完全支持中文和英文
- 用户可以在设置中切换语言

---

### 4.2 生产环境部署

#### 任务清单:
- [ ] **后端部署**:
  - [ ] 设置生产数据库（带备份）
  - [ ] 配置 CDN（用于音频/图片）
  - [ ] 设置监控和日志（Sentry, Datadog）
  - [ ] 配置 CI/CD（GitHub Actions）
  - [ ] 设置域名和 SSL

- [ ] **iOS 应用发布**:
  - [ ] 完成 App Store 元数据（中英文）
  - [ ] 准备截图和预览视频
  - [ ] 提交 App Store Review
  - [ ] 设置 TestFlight 测试

- [ ] **合规与安全**:
  - [ ] 隐私政策
  - [ ] 服务条款
  - [ ] GDPR/中国网络安全法合规

**验收标准**:
- 后端 99.9% 可用性
- iOS 应用通过 App Store 审核
- 所有法律文档就位

---

## 📊 Phase 5: 优化与增长 (持续)

### 5.1 数据分析与优化

#### 任务清单:
- [ ] **集成分析工具**:
  - [ ] Mixpanel 或 Amplitude（用户行为）
  - [ ] 跟踪关键指标:
    - DAU/MAU
    - 每个 Layer 的展开率
    - 平均阅读时间
    - 收藏率
    - 分享率

- [ ] **A/B 测试**:
  - [ ] 测试不同的 TL;DR 长度
  - [ ] 测试不同的标题风格
  - [ ] 测试不同的视觉设计

**验收标准**:
- 数据驱动的决策流程
- 每月至少 1 个 A/B 测试

---

### 5.2 AI 改进

#### 任务清单:
- [ ] **提示词优化**:
  - [ ] 分析用户反馈（哪些内容最受欢迎）
  - [ ] 迭代 `Prompt.md` 模板
  - [ ] 实验不同的 LLM（Claude vs GPT-4 vs Gemini）

- [ ] **个性化**:
  - [ ] 基于阅读历史的推荐
  - [ ] 基于向量相似度的「相关洞见」
  - [ ] 用户可以调整内容详细程度

**验收标准**:
- 内容质量持续提升
- 用户留存率 > 40% (7天)

---

### 5.3 社区与营销

#### 任务清单:
- [ ] **社交功能** (可选):
  - [ ] 用户可以评论/讨论
  - [ ] 用户可以投票（有用/无用）
  - [ ] 社区策展的「精选集」

- [ ] **营销渠道**:
  - [ ] Product Hunt 发布
  - [ ] Twitter/X 营销
  - [ ] 播客嘉宾推广
  - [ ] 内容营销（博客）

**验收标准**:
- 首月 1000+ 下载
- 3 个月内 5000+ MAU

---

## 🛠 开发工具与资源

### 关键工具
- **设计**: Figma
- **iOS 开发**: Xcode 15+, SwiftUI
- **后端**: Node.js/Python, PostgreSQL
- **AI**: Claude API (Anthropic), Whisper API (OpenAI)
- **部署**: Railway/Render (后端), TestFlight → App Store (iOS)
- **监控**: Sentry, Mixpanel

### 关键文档
- **产品**: `PRD.md`
- **AI 提示**: `Prompt.md` ⭐ 核心
- **质量标准**: `9prefered.txt`
- **当前原型**: `web-preview.html`

---

## ⚠️ 风险与依赖

### 高风险项
1. **内容质量**: AI 生成的内容必须达到 `9prefered.txt` 标准
   - 缓解: 人工审核 + 持续提示词优化

2. **API 成本**: Claude + Whisper API 可能很昂贵
   - 缓解: 批量处理、缓存、成本监控

3. **App Store 审核**: 可能因内容政策被拒
   - 缓解: 明确内容审核流程、提供内容来源

### 外部依赖
- Anthropic Claude API 稳定性
- OpenAI Whisper API 稳定性
- 播客平台的 RSS feeds 可用性

---

## 📅 时间线总结

| Phase | 时长 | 关键里程碑 |
|-------|------|-----------|
| Phase 0-1 ✅ | 已完成 | 交互原型 + iOS 基础架构 |
| Phase 2 | 2-3周 | 完整的静态 iOS 应用 (10-20 洞见) |
| Phase 3 | 3-4周 | 后端 + AI 管道 + 动态数据 |
| Phase 4 | 2-3周 | 双语支持 + App Store 发布 |
| Phase 5 | 持续 | 优化、增长、社区 |

**总计**: ~8-10 周到 MVP 发布

---

## 🎯 下一步行动

### 立即开始 (本周)
1. **决策点**:
   - [ ] 确认要先完成静态 iOS 应用（Phase 2）还是直接跳到后端（Phase 3）
   - [ ] 如果选择 Phase 2: 选择 10-20 个播客源
   - [ ] 如果选择 Phase 3: 确定后端技术栈

2. **快速胜利**:
   - [ ] 使用 `Prompt.md` + Claude 手动生成 2-3 个新洞见
   - [ ] 将它们添加到 `web-preview.html` 验证质量
   - [ ] 转换 1-2 个到 SwiftUI 验证 iOS 数据模型

3. **设置开发环境**:
   - [ ] 在 Mac 上确保 Xcode 可以构建 `InsightSphereApp/`
   - [ ] 如果需要后端，设置本地 Node.js/Python 环境
   - [ ] 注册 Anthropic API 密钥

---

## 💡 成功指标

### MVP 阶段（Phase 2 结束）
- [ ] iOS 应用可以在真机运行
- [ ] 10-20 个高质量洞见
- [ ] 流畅的 3 层交互
- [ ] 收藏和历史功能正常

### Beta 阶段（Phase 4 结束）
- [ ] App Store 上线
- [ ] 后端 API 稳定运行
- [ ] 每天自动处理 5+ 个新播客
- [ ] 100+ TestFlight 测试用户

### 增长阶段（Phase 5）
- [ ] 5000+ MAU
- [ ] 7 天留存 > 40%
- [ ] NPS > 50
- [ ] 用户平均每周阅读 3+ 洞见

---

## 📝 备注

- 本文档是活文档，应随项目进展更新
- 每个 Phase 完成后创建回顾文档（`PHASE_X_RETROSPECTIVE.md`）
- 所有设计决策记录在 `docs/decisions/` 目录
- 使用 GitHub Issues 跟踪具体任务

**最后更新**: 2025-10-14
**项目状态**: Phase 1 完成，准备 Phase 2
