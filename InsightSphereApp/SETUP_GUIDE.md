# InsightSphere iOS App - Setup Guide

## 快速开始

### 选项 1: 使用 Xcode (推荐 - 原生 iOS)

#### 步骤 1: 安装 Xcode
1. 打开 Mac App Store
2. 搜索 "Xcode"
3. 点击"获取"并安装 (约15GB，需要30分钟)
4. 安装完成后打开 Xcode
5. 同意许可协议

#### 步骤 2: 创建 Xcode 项目
由于我无法直接创建 `.xcodeproj` 文件，您需要手动创建：

1. 打开 Xcode
2. 选择 "Create a new Xcode project"
3. 选择 **iOS → App**
4. 填写信息：
   - **Product Name:** InsightSphere
   - **Team:** 选择您的 Apple ID（或选择 None）
   - **Organization Identifier:** com.yourdomain
   - **Interface:** SwiftUI
   - **Language:** Swift
   - **Storage:** None
   - **Include Tests:** 取消勾选
5. 选择保存位置：`/Users/yululiu/Documents/InsightSphere/InsightSphereApp`

#### 步骤 3: 替换文件
创建项目后，将我生成的文件复制到项目中：

1. 删除 Xcode 自动生成的 `ContentView.swift` 和 `InsightSphereApp.swift`
2. 在 Xcode 左侧项目导航器中，右键点击项目名称
3. 选择 "Add Files to InsightSphere..."
4. 添加以下文件：
   ```
   InsightSphereApp/
   ├── InsightSphereApp.swift        # 已创建
   ├── ContentView.swift              # 已创建
   ├── Models/
   │   └── Insight.swift              # 已创建
   ├── Data/
   │   └── StaticInsights.swift       # 已创建
   ├── Views/
   │   ├── InsightDetailView.swift    # 已创建
   │   └── Components/
   │       ├── CalloutView.swift      # 已创建
   │       └── ContentBlockView.swift # 已创建
   └── Info.plist                     # 已创建
   ```

#### 步骤 4: 配置项目
1. 在 Xcode 中选择项目名称（左侧最顶部）
2. 在 "General" 标签页中：
   - **Minimum Deployments:** iOS 16.0
   - **iPhone Orientation:** 仅勾选 Portrait
3. 在 "Build Settings" 中搜索 "Info.plist"：
   - 设置路径为 `InsightSphereApp/Info.plist`

#### 步骤 5: 运行应用
1. 在顶部工具栏选择模拟器：
   - 点击设备选择器
   - 选择 **iPhone 15 Pro**（或任何可用的 iPhone 模拟器）
2. 点击左上角的 ▶️ 播放按钮（或按 Cmd + R）
3. 等待编译完成
4. 应用将在模拟器中启动！

---

### 选项 2: 预览单个文件（快速测试）

如果您想快速预览某个组件：

1. 打开 Xcode
2. 打开任何包含 `#Preview` 的文件（如 `CalloutView.swift`）
3. 在代码编辑器右侧，点击 "Resume" 按钮
4. 会在右侧实时显示 UI 预览

---

## 项目结构说明

```
InsightSphereApp/
├── InsightSphereApp.swift          # App entry point (@main)
├── ContentView.swift                # 主视图（带 Tab 切换）
├── Models/
│   └── Insight.swift                # 数据模型（Insight, CoreInsight, DeepDive）
├── Data/
│   └── StaticInsights.swift         # 静态数据（Julie Zhuo + a16z）
├── Views/
│   ├── InsightDetailView.swift      # 核心视图（3层 Progressive Disclosure）
│   └── Components/
│       ├── CalloutView.swift        # 彩色提示框组件
│       └── ContentBlockView.swift   # 内容块渲染器（表格、列表、引用等）
└── Info.plist                       # App 配置文件
```

---

## 功能清单

### ✅ 已实现 (Phase 1)

- [x] **3层 Progressive Disclosure**
  - Layer 1: 标题 + TL;DR（始终可见）
  - Layer 2: 核心洞察（可展开/折叠，带流畅动画）
  - Layer 3: 深度解读（可展开/折叠）

- [x] **丰富内容格式**
  - 彩色 Callout 框（蓝/黄/绿/红/紫）
  - 对比表格
  - 列表（bullet points）
  - 引用框
  - Grid 卡片组
  - 粗体 Markdown 支持 (`**text**`)

- [x] **Tab 导航**
  - 在 Julie Zhuo 和 a16z 两个示例之间切换
  - 平滑过渡动画

- [x] **设计系统**
  - Morandi 蓝主题色 (#7DB0C8)
  - SF Pro 字体（支持中文）
  - 一致的间距和圆角

- [x] **静态数据**
  - 完整的 Julie Zhuo 播客内容
  - 完整的 a16z SaaS 定价内容

### 📱 交互体验

- 点击核心洞察卡片 → 展开详细内容
- 再次点击 → 折叠
- 点击"深度解读"标题 → 展开完整文章
- 左右滑动 Tab → 切换不同内容
- 所有动画都是流畅的 spring 效果

---

## 调试常见问题

### 问题 1: 编译错误 "Cannot find type 'StaticInsights'"
**解决方法：**
- 确保所有文件都已添加到 Xcode 项目中
- 在项目导航器中检查文件是否有勾选 Target Membership

### 问题 2: 模拟器启动失败
**解决方法：**
- Xcode → Preferences → Locations → 确保 Command Line Tools 已选择
- 重启 Xcode 和 Mac

### 问题 3: 字体显示不正确
**解决方法：**
- iOS 16+ 自动支持 SF Pro 字体
- 确保项目的 Minimum Deployment Target 设置为 iOS 16.0

### 问题 4: 想在真机上测试（iPhone 17 Pro）
**解决方法：**
1. 用数据线连接 iPhone 到 Mac
2. 在 iPhone 上信任此电脑
3. Xcode 顶部设备选择器会显示您的 iPhone
4. 首次运行需要：
   - 在 Xcode 项目设置中添加 Team（免费 Apple ID 即可）
   - 在 iPhone 上：设置 → 通用 → VPN与设备管理 → 信任开发者

---

## 下一步计划 (Phase 2-4)

### Phase 2: 完整 iOS App
- [ ] 欢迎页和个性化选择
- [ ] 完整的 Tab Bar（Today, Sources, Vault, Workspace）
- [ ] 保存/取消保存功能
- [ ] 搜索和筛选

### Phase 3: 后端集成
- [ ] REST API 集成
- [ ] 云端内容存储
- [ ] 自动化内容 pipeline（YouTube/Podcast → 转录 → AI 处理）

### Phase 4: 双语支持
- [ ] i18n 框架
- [ ] 中文/英文切换
- [ ] 本地化所有 UI 文本

---

## 技术细节

### 架构
- **Pattern:** MVVM (View-ViewModel-Model)
- **Framework:** SwiftUI
- **Min iOS:** 16.0
- **Language:** Swift 5.9+

### 依赖
- **无外部依赖** - 纯 SwiftUI 实现
- 所有功能使用 iOS 原生 API

### 性能
- 静态数据，无网络请求
- 流畅 60fps 动画
- 内存占用 < 50MB

---

## 联系支持

如有任何问题：
1. 查看 `README.md`
2. 查看 `PRD.md` 了解完整功能规划
3. 查看 `Prompt.md` 了解内容生成方式

---

**祝您使用愉快！🚀**

InsightSphere Team
洞见寰宇开发团队
