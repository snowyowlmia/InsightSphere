# 🚀 InsightSphere MVP 完整开发路线图

**更新时间**: 2025-10-20
**当前状态**: Google登录完成，准备全面优化
**目标**: 打造一个精美、功能完善的MVP产品

---

## 📊 当前进度

```
核心功能: ████████████████████░ 95% ✅
认证系统: ███████████░░░░░░░░░░ 50% (Google ✅, Apple ⬜)
UI设计:   ██████░░░░░░░░░░░░░░░ 30% (基础完成，需要全面优化)
Collections: ░░░░░░░░░░░░░░░░░░░░ 0% (待开发)
运营能力: ░░░░░░░░░░░░░░░░░░░░ 0% (上线后更新机制)
```

---

## 🎯 新增需求整理

### 你提出的7个新需求：

1. **UI全面优化** - 图标、页面布局、视觉设计
2. **自定义收藏夹** - 用户可以创建文件夹分类收藏
3. **历史页面快捷收藏** - 支持iOS风格的一键收藏+选择文件夹
4. **Featured Collections** - 精选内容展示
5. **历史页面推荐** - 在下方随机推荐已处理视频
6. **优化内容生成质量** - Polish Claude的输出
7. **数据库可扩展性** - 评估容量和多用户支持
8. **特殊场景处理** - 超长无字幕视频（>60分钟）
9. **上线后运营能力** - 持续更新Collections的机制

---

## 📋 完整任务清单（按优先级重新规划）

---

## 🔴 第一阶段：核心功能完善（必须完成）

### 1.1 认证系统完善 ⭐⭐⭐
**优先级**: 🔴 最高
**预计时间**: 2-3小时
**负责人**: 你（或AI协助）

#### 任务：
- [ ] **Apple Sign-In集成**
  - 配置Apple Developer Console
  - 实现iOS端Apple登录
  - 测试完整登录流程

**为什么重要**: App Store强制要求，没有这个无法发布

---

### 1.2 URL验证和错误处理 ⭐⭐
**优先级**: 🔴 高
**预计时间**: 1小时
**技术复杂度**: 低

#### 任务：
- [ ] **后端URL格式验证**
  ```typescript
  // backend/src/utils/urlValidator.ts
  - 验证YouTube URL格式
  - 支持多种变体（youtube.com, youtu.be, shorts）
  - 返回友好错误消息
  ```

- [ ] **特殊场景处理：超长无字幕视频**
  ```typescript
  // 检测逻辑：
  - 如果视频 >60分钟 && 无字幕 && Whisper成本 >$1
  - 返回友好提示：
    "该视频时长较长且无字幕，转录成本约为$X.XX，
     是否继续？（或建议用户等待后续支持批量处理）"
  - 可选：添加到待处理队列，后台慢慢处理
  ```

**为什么重要**: 防止用户输入无效URL，控制成本

---

## 🟡 第二阶段：UI/UX全面升级（强烈建议）

### 2.1 UI设计全面优化 ⭐⭐⭐
**优先级**: 🟡 高
**预计时间**: 4-6小时
**技术复杂度**: 中等

#### 当前问题：
- 图标不够精美
- 页面布局过于简单
- 缺乏品牌感和视觉层次

#### 优化方案：

**2.1.1 图标系统升级**
```swift
// 使用SF Symbols或自定义图标
- [ ] 底部Tab图标替换（更精美的图标）
  - Home: 从house改为star.circle.fill
  - History: 从clock改为clock.arrow.circlepath
  - Vault: 从heart改为folder.badge.person.crop
  - Settings: 从gear改为person.circle.fill

- [ ] Layer2 Insights图标优化
  - 使用更丰富的SF Symbols
  - 添加渐变色彩
  - 增加图标大小和间距
```

**2.1.2 页面布局优化**
```swift
// HomeView优化
- [ ] 添加渐变背景或毛玻璃效果
- [ ] URL输入框改为卡片样式（带阴影）
- [ ] "生成洞见"按钮改为渐变色+图标
- [ ] 添加空状态插画（首次使用提示）

// InsightDetailView优化
- [ ] 标题区域添加背景图片虚化效果
- [ ] Layer展开/折叠动画优化
- [ ] 代码块语法高亮（如果有）
- [ ] 引用块样式美化

// HistoryView优化
- [ ] 列表项改为卡片式布局
- [ ] 添加缩略图占位图
- [ ] 滑动手势优化
- [ ] 空状态友好提示

// VaultView优化
- [ ] 文件夹网格布局
- [ ] 收藏项缩略图优化
- [ ] 添加搜索和排序功能
```

**2.1.3 配色和字体优化**
```swift
// 保持Morandi Blue基础上增强
- [ ] 增加次要颜色（橙色accent用于重要按钮）
- [ ] 文字层次更清晰（大小、颜色、字重）
- [ ] 卡片阴影和圆角统一
- [ ] 按钮hover/按下状态更明显
```

**参考设计**:
- Apple Notes
- Things 3
- Notion iOS

---

### 2.2 加载状态和反馈优化 ⭐⭐
**优先级**: 🟡 中
**预计时间**: 2-3小时

#### 任务：
```swift
- [ ] 创建精美的LoadingView
  - 阶段提示：
    1️⃣ "正在获取视频信息..." (5秒)
    2️⃣ "正在提取字幕..." (10-20秒)
    3️⃣ "AI正在分析内容..." (60-90秒)
  - 进度条动画
  - 可取消按钮

- [ ] 错误提示优化
  - 不同错误类型不同图标和建议
  - 网络错误：提示检查连接
  - 无效URL：提示URL格式
  - 服务器错误：提示稍后重试

- [ ] 成功反馈动画
  - 收藏成功：心形动画
  - 分享成功：Toast提示
```

---

## 🟢 第三阶段：高级功能开发（提升产品力）

### 3.1 自定义收藏夹功能 ⭐⭐⭐
**优先级**: 🟢 中高
**预计时间**: 4-5小时
**技术复杂度**: 中等

#### 功能设计：

**数据库设计**:
```sql
-- 收藏夹表
CREATE TABLE folders (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES users(id),
  name TEXT NOT NULL,
  icon TEXT,  -- SF Symbol名称，如 "folder.fill.badge.person.crop"
  color TEXT, -- 文件夹颜色，如 "#FF6B6B"
  sort_order INT DEFAULT 0,
  created_at TIMESTAMP DEFAULT NOW()
);

-- 更新user_favorites表
ALTER TABLE user_favorites ADD COLUMN folder_id UUID REFERENCES folders(id);

-- 默认文件夹
-- 系统自动创建一个"默认收藏"文件夹
```

**iOS实现**:
```swift
// Models/Folder.swift
struct Folder: Identifiable, Codable {
    let id: UUID
    let name: String
    let icon: String  // SF Symbol
    let color: String // Hex color
    var insightCount: Int
}

// Services/FolderManager.swift
class FolderManager: ObservableObject {
    @Published var folders: [Folder] = []
    @Published var lastUsedFolderId: UUID?

    func createFolder(name: String, icon: String, color: String)
    func deleteFolder(id: UUID)
    func renameFolder(id: UUID, newName: String)
    func getFolderInsights(folderId: UUID) -> [Insight]
}

// Views/VaultView.swift 改版
VaultView {
    // 顶部：文件夹网格（2列或3列）
    // 点击文件夹 → 显示该文件夹内的insights
    // 长按文件夹 → 编辑/删除
    // + 按钮创建新文件夹
}

// Views/CreateFolderView.swift (新建)
- 文件夹名称输入
- 图标选择器（显示常用SF Symbols网格）
- 颜色选择器（预设6-8种颜色）
```

**API Endpoints**:
```typescript
// backend/src/index.ts
POST   /api/folders           - 创建文件夹
GET    /api/folders           - 获取用户所有文件夹
PUT    /api/folders/:id       - 更新文件夹
DELETE /api/folders/:id       - 删除文件夹

POST   /api/folders/:id/insights/:insightId  - 添加到文件夹
DELETE /api/folders/:id/insights/:insightId  - 从文件夹移除
```

---

### 3.2 历史页面快捷收藏 ⭐⭐
**优先级**: 🟢 中
**预计时间**: 2小时
**依赖**: 3.1 自定义收藏夹功能

#### 功能设计：

**iOS实现**:
```swift
// HistoryView.swift 修改
- [ ] 每个历史项右侧添加心形图标
- [ ] 点击心形：
  - 如果只有1个文件夹 → 直接收藏到默认文件夹
  - 如果有多个文件夹 → 弹出sheet选择文件夹
  - 记住上次选择的文件夹（UserDefaults）

- [ ] 已收藏的显示实心红心
- [ ] 未收藏的显示空心灰心

// 参考iOS Mail应用的"标记为已读"手势
- [ ] 可选：左滑显示"收藏"按钮
```

**用户体验**:
1. 用户查看历史记录
2. 看到喜欢的内容，点击心形图标
3. 如果有多个文件夹，弹出选择器：
   - "默认收藏" ⭐
   - "工作相关" 💼
   - "个人成长" 🌱
   - 最近使用的文件夹会置顶
4. 选择后立即收藏，心形变红

---

### 3.3 Featured Collections功能 ⭐⭐⭐
**优先级**: 🟢 中高
**预计时间**: 5-6小时
**技术复杂度**: 中等

#### 功能设计：

**数据库已有schema** (CLAUDE.md中已定义):
```sql
-- collections表（已在数据库中创建）
CREATE TABLE collections (
  id UUID PRIMARY KEY,
  name TEXT NOT NULL,
  name_zh TEXT,        -- 中文名称
  description TEXT,
  category VARCHAR(50), -- 'productivity' | 'investing' | 'health' | 'tech'
  is_featured BOOLEAN DEFAULT false,
  cover_image_url TEXT,  -- 新增：封面图
  sort_order INT DEFAULT 0,
  created_at TIMESTAMP DEFAULT NOW()
);

-- collection_items表
CREATE TABLE collection_items (
  id UUID PRIMARY KEY,
  collection_id UUID NOT NULL REFERENCES collections(id),
  insight_id UUID NOT NULL REFERENCES insights(id),
  sort_order INT DEFAULT 0,
  created_at TIMESTAMP DEFAULT NOW(),
  UNIQUE(collection_id, insight_id)
);
```

**内容准备** (需要你手动准备):
```bash
# 步骤1：预处理优质内容
推荐以下主题的Collections：
1. 📈 投资理财入门 (5-7个视频)
   - 指数基金投资
   - FIRE运动
   - 股市基础知识

2. 🧠 个人成长与习惯 (5-7个视频)
   - 早起习惯
   - 时间管理
   - 专注力训练

3. 💻 科技前沿 (5-7个视频)
   - AI大模型
   - Web3入门
   - 编程技巧

4. 🏃 健康与健身 (5-7个视频)
   - 跑步入门
   - 营养科学
   - 冥想指南

# 步骤2：手动生成insights
- 选择优质YouTube视频
- 用你的应用生成insights
- 记录insight IDs

# 步骤3：创建Collections（用SQL或API）
INSERT INTO collections (name, name_zh, category, is_featured) VALUES
('Investing 101', '投资理财入门', 'investing', true),
('Personal Growth', '个人成长与习惯', 'productivity', true),
...

INSERT INTO collection_items (collection_id, insight_id, sort_order) VALUES
('collection-uuid-1', 'insight-uuid-1', 0),
('collection-uuid-1', 'insight-uuid-2', 1),
...
```

**API Endpoints**:
```typescript
// backend/src/index.ts
GET /api/collections/featured
  Response: {
    collections: [
      {
        id, name, nameZh, category, coverImageUrl,
        insightCount: 5,
        insights: [ /* 前3个insights预览 */ ]
      }
    ]
  }

GET /api/collections/:id/insights
  Response: {
    collection: { id, name, description },
    insights: [ /* 完整列表 */ ]
  }
```

**iOS实现**:
```swift
// Views/HomeView.swift 添加
VStack {
  // 顶部：URL输入
  // 中间：Featured Collections横向滚动
  ScrollView(.horizontal) {
    HStack {
      ForEach(collections) { collection in
        CollectionCard(collection)
          .onTapGesture {
            navigateToCollection(collection)
          }
      }
    }
  }
}

// Views/CollectionCard.swift (新建)
struct CollectionCard: View {
  // 卡片样式：
  // - 封面图（渐变背景 + emoji图标）
  // - 标题（中英双语）
  // - 视频数量
  // - 第一个insight的缩略图
}

// Views/CollectionDetailView.swift (新建)
struct CollectionDetailView: View {
  // 显示Collection内所有insights
  // 网格或列表布局
  // 点击 → InsightDetailView
}
```

---

### 3.4 历史页面推荐功能 ⭐⭐
**优先级**: 🟢 中
**预计时间**: 2-3小时
**依赖**: 3.3 Collections功能

#### 功能设计：

```swift
// HistoryView.swift 底部添加
VStack {
  // 顶部：用户的历史记录列表
  List(historyItems) { ... }

  // 底部：推荐区域
  VStack(alignment: .leading) {
    Text("你可能感兴趣")
      .font(.headline)
      .padding(.leading)

    // 横向滚动推荐卡片
    ScrollView(.horizontal) {
      HStack {
        ForEach(recommendedInsights) { insight in
          RecommendationCard(insight)
        }
      }
    }
  }
}

// 推荐逻辑（简单版）：
- 从Featured Collections中随机选3-5个
- 排除用户已查看过的
- 优先推荐用户当前浏览类别相关的

// 推荐逻辑（高级版，可选）：
- 基于用户历史记录的类别统计
- 如果用户看了很多投资类 → 推荐更多投资内容
```

---

### 3.5 内容生成质量优化 ⭐⭐
**优先级**: 🟢 中
**预计时间**: 2-3小时
**技术复杂度**: 中等

#### 优化方向：

**3.5.1 Prompt优化**
```markdown
// 当前Prompt.md的问题和改进
- [ ] 审查并改进Prompt.md
  - 更清晰的角色定义
  - 更具体的输出格式要求
  - 增加示例（few-shot learning）
  - 明确禁止的内容（避免敏感话题）

- [ ] 针对不同类型内容调整Prompt
  - 技术类：更注重原理和实践
  - 投资类：更注重数据和案例
  - 健康类：更注重科学依据
```

**3.5.2 后处理优化**
```typescript
// backend/src/services/claudeService.ts
- [ ] 内容质量检查
  - 检查Layer2是否有4-6个insights
  - 检查每个insight长度是否合理（150-250字）
  - 检查是否有引用和例子
  - 如果质量不够 → 重新生成（最多2次）

- [ ] Markdown格式优化
  - 统一标题级别
  - 优化列表和引用块格式
  - 移除多余空行
  - 确保代码块正确闭合
```

**3.5.3 用户反馈收集**
```swift
// InsightDetailView.swift 添加
- [ ] "这个洞见有帮助吗？" 反馈按钮
  - 👍 有帮助
  - 👎 不太好（可选填原因）
- [ ] 收集反馈数据用于持续优化Prompt
```

---

## 🔵 第四阶段：运营和可扩展性（长期规划）

### 4.1 数据库可扩展性评估 ⭐⭐⭐
**优先级**: 🔵 中长期
**预计时间**: 2小时（分析）+ 实施时间待定

#### 评估内容：

**4.1.1 当前Supabase配置**
```sql
-- 当前使用：Supabase Free Tier
存储: 500MB
数据库连接: 60 connections
数据传输: 2GB/月

-- 数据量估算：
每个insight平均大小:
  - transcript: ~10KB
  - layer2_insights: ~2KB (JSON)
  - layer3_content: ~5KB (JSON)
  - 总计: ~17KB/insight

1000个insights = 17MB
10000个insights = 170MB ✅ 在500MB内

-- 用户数估算：
每个用户记录: ~1KB
1000用户 = 1MB
10000用户 = 10MB ✅

-- 结论：Free Tier可以支持5000-10000用户规模
```

**4.1.2 升级计划**
```
1000 MAU (月活跃用户):
- Supabase Free Tier ✅ 足够
- 数据库大小: <200MB
- API请求: <100K/月

5000 MAU:
- 升级到 Supabase Pro ($25/月) ✅ 推荐
- 数据库大小: 8GB限制
- API请求: 500K/月

10000+ MAU:
- 考虑自建PostgreSQL或升级到Team Plan
- CDN加速静态资源
- Redis缓存层
```

**4.1.3 数据库优化**
```sql
-- 索引优化
- [ ] 创建常用查询的索引
  CREATE INDEX idx_insights_user_favorites ON user_favorites(user_id);
  CREATE INDEX idx_insights_created_at ON insights(created_at DESC);

-- 数据清理策略
- [ ] 定期清理未使用的数据
  - 删除6个月以上未访问的anonymous用户数据
  - 压缩旧的transcript文本

-- 分表策略（可选，用户量>50K时考虑）
- [ ] 按时间分区insights表
  - insights_2025_q1
  - insights_2025_q2
```

---

### 4.2 上线后Collection更新机制 ⭐⭐⭐
**优先级**: 🔵 长期
**预计时间**: 3-4小时（初版）

#### 方案设计：

**方案1：管理后台（推荐）**
```typescript
// 创建简单的Admin Web界面
// admin-panel/

// 功能：
- [ ] 登录认证（管理员账号）
- [ ] 视频URL批量导入
- [ ] 一键生成insights
- [ ] Collection管理
  - 创建/编辑/删除Collection
  - 添加/移除insights到Collection
  - 调整排序
- [ ] 内容预览和发布

// 技术栈：
- Next.js简单后台
- 或者使用Retool等低代码平台
- 或者用Supabase Dashboard直接操作
```

**方案2：命令行工具**
```bash
# scripts/manage-collections.js

# 使用方式：
node scripts/manage-collections.js add-video \
  --url "https://youtube.com/watch?v=xxx" \
  --collection "investing-101"

node scripts/manage-collections.js create-collection \
  --name "AI Fundamentals" \
  --category "tech"

node scripts/manage-collections.js publish-collection \
  --id "collection-uuid"
```

**方案3：自动化工作流（高级）**
```yaml
# .github/workflows/update-collections.yml
- 你维护一个 collections.yaml 文件
- 提交更新后，GitHub Actions自动：
  1. 调用API生成insights
  2. 更新数据库
  3. 发送通知（可选）

# collections.yaml 示例：
collections:
  - name: "Investing 101"
    videos:
      - url: "https://youtube.com/watch?v=xxx"
        title: "Index Fund Basics"
      - url: "https://youtube.com/watch?v=yyy"
        title: "FIRE Movement"
```

#### 推荐实施步骤：
1. **MVP阶段**：手动用SQL直接操作数据库
2. **上线初期**：用命令行脚本管理（方案2）
3. **用户增长后**：开发简单管理后台（方案1）

---

### 4.3 特殊场景处理优化 ⭐⭐
**优先级**: 🔵 中
**预计时间**: 2-3小时

#### 场景1：超长无字幕视频（>60分钟）

**当前问题**：
- 1小时视频 Whisper成本 = $0.36
- 3小时视频 = $1.08（太贵）

**解决方案**：
```typescript
// backend/src/services/transcriptService.ts
async function getTranscript(url: string) {
  const videoInfo = await getVideoInfo(url); // 获取时长、是否有字幕

  // 检查1：视频时长 >60分钟 && 无字幕
  if (videoInfo.duration > 3600 && !videoInfo.hasSubtitles) {
    const estimatedCost = (videoInfo.duration / 60) * 0.006;

    // 成本 >$0.50，提示用户
    if (estimatedCost > 0.5) {
      throw new Error(
        `该视频时长${Math.round(videoInfo.duration/60)}分钟且无字幕，` +
        `转录成本约$${estimatedCost.toFixed(2)}。\n` +
        `建议选择有字幕的视频，或联系客服申请批量处理。`
      );
    }
  }

  // 继续正常流程...
}
```

**替代方案（可选）**：
```typescript
// 加入"待处理队列"
- [ ] 创建 pending_videos 表
- [ ] 用户提交长视频 → 加入队列
- [ ] 后台定期批量处理（凌晨处理，成本更可控）
- [ ] 处理完成后推送通知
```

#### 场景2：其他边缘情况
```typescript
- [ ] 私有视频 → 友好提示"视频不可访问"
- [ ] 已删除视频 → 提示"视频已被删除"
- [ ] 直播回放 → 可能超长，同上处理
- [ ] 多语言视频 → 优先选择英文/中文字幕
```

---

## 📅 建议开发时间线

### 本周（Week 1）: 核心功能完善 + UI优化
**目标**: 让应用好看又好用

#### Day 1-2 (6-8小时):
- [x] Google Sign-In ✅ 已完成
- [ ] Apple Sign-In (2-3小时)
- [ ] URL验证 (1小时)
- [ ] UI优化开始：图标系统 (2小时)

#### Day 3-4 (6-8小时):
- [ ] UI优化继续：页面布局 (4小时)
- [ ] 加载状态和错误提示优化 (2-3小时)
- [ ] 基础测试 (1小时)

#### Day 5 (3-4小时):
- [ ] UI优化完善和调整
- [ ] 整体测试和bug修复

**Week 1 交付物**:
- ✅ 认证系统完整（Google + Apple）
- ✅ UI大幅提升，看起来专业
- ✅ 基本错误处理完善

---

### 第二周（Week 2）: 高级功能开发
**目标**: 增加产品差异化功能

#### Day 1-3 (9-12小时):
- [ ] 自定义收藏夹功能 (4-5小时)
  - 数据库schema
  - API endpoints
  - iOS UI实现
- [ ] 历史页面快捷收藏 (2小时)
- [ ] Featured Collections准备 (3-4小时)
  - 后端API
  - 手动准备5-10个优质内容

#### Day 4-5 (6-8小时):
- [ ] Collections iOS UI (3-4小时)
- [ ] 历史页面推荐功能 (2小时)
- [ ] 内容质量优化和测试 (2小时)

**Week 2 交付物**:
- ✅ 收藏夹系统完整
- ✅ Collections展示精美
- ✅ 产品功能完善

---

### 第三周（Week 3）: 测试和发布准备
**目标**: 稳定性和发布就绪

#### Day 1-2 (6-8小时):
- [ ] 全面测试（各种视频、场景）
- [ ] 性能优化
- [ ] bug修复

#### Day 3-4 (6-8小时):
- [ ] TestFlight准备
  - App图标和Launch Screen
  - App Store截图
  - 描述和关键词
- [ ] 内测版发布

#### Day 5 (2-3小时):
- [ ] 收集内测反馈
- [ ] 紧急bug修复

**Week 3 交付物**:
- ✅ TestFlight版本上线
- ✅ 开始内测

---

### 第四周+（Week 4+）: 运营和迭代
- [ ] 数据库可扩展性评估
- [ ] Collection更新机制开发
- [ ] 根据用户反馈迭代
- [ ] 准备App Store正式发布

---

## ✅ MVP完成标准（更新版）

### 核心功能 ✅
- [x] Google Sign-In工作正常
- [ ] Apple Sign-In工作正常
- [x] URL输入和生成insights
- [x] 历史记录和收藏功能
- [x] 分享功能
- [ ] 自定义收藏夹
- [ ] Featured Collections

### UI/UX ✅
- [ ] 界面精美、专业
- [ ] 图标系统完善
- [ ] 加载状态友好
- [ ] 错误提示清晰

### 质量保障 ✅
- [ ] 至少10个不同视频测试通过
- [ ] 无明显性能问题
- [ ] 特殊场景处理（长视频、无字幕）
- [ ] 成本可控（<$100/月初期）

### 发布就绪 ✅
- [ ] App图标和启动页
- [ ] TestFlight build成功
- [ ] App Store素材准备
- [ ] 用户协议和隐私政策

---

## 💰 预算和成本预估

### 开发阶段成本（测试用）
```
API测试: ~$20-50
预处理Collections内容: ~$10-20
总计: ~$30-70
```

### 运营成本（月度）
```
1000 MAU:
- Supabase: $0 (Free Tier)
- Claude API: ~$60-100
- Whisper API: ~$10-20
- 总计: ~$70-120/月

5000 MAU:
- Supabase: $25/月
- Claude API: ~$300-500
- Whisper API: ~$50-100
- 总计: ~$375-625/月

收入预测（10%转化率）:
- 500付费用户 × $4.99 = $2,495/月
- 利润: $2,495 - $625 = $1,870/月 ✅
```

### 可扩展性
```
10000 MAU:
- 需要升级Supabase到Team Plan (~$50-100/月)
- Claude API成本: ~$1000-1500/月
- 总成本: ~$1100-1600/月

收入预测:
- 1000付费用户 × $4.99 = $4,990/月
- 利润: $4,990 - $1,600 = $3,390/月 ✅ 健康
```

---

## 🎯 下一步行动建议

### 立即开始（今天）：
1. **决定是否先完成Apple Sign-In**
   - 如果想快速TestFlight → 先做Apple登录
   - 如果想先看到效果 → 先做UI优化

2. **我的建议顺序**：
   ```
   Day 1: Apple Sign-In (3小时)
        → 认证系统完整，可以发布

   Day 2: UI优化 - 图标和HomeView (4小时)
        → 立即看到视觉提升

   Day 3: UI优化 - 其他页面 (4小时)
        → 整体界面焕然一新

   Day 4: 自定义收藏夹 (5小时)
        → 核心功能差异化

   Day 5: Collections准备 (4小时)
        → 内容就绪
   ```

### 你想先从哪个开始？

**选项A**: 先完成Apple Sign-In + URL验证（必须项）
**选项B**: 先做UI优化（立即看到效果）
**选项C**: 先开发自定义收藏夹（功能差异化）

告诉我你的选择，我们立即开始！🚀
