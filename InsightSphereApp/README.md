# InsightSphere iOS App

**洞见寰宇** - AI-curated technology insights through progressive disclosure

## 项目结构

```
InsightSphereApp/
├── InsightSphereApp/               # Main app code
│   ├── App/                       # App entry point
│   ├── Models/                    # Data models
│   ├── Views/                     # SwiftUI views
│   │   ├── Components/           # Reusable components
│   │   ├── MainFeed/             # Main feed screen
│   │   └── InsightDetail/        # Detail view with 3 layers
│   ├── ViewModels/               # View models (MVVM)
│   ├── Services/                 # Data services
│   ├── Resources/                # Assets, colors, fonts
│   └── Data/                     # Static JSON data
├── Assets.xcassets/              # Images and colors
└── Info.plist                    # App configuration
```

## 技术栈

- **Language:** Swift 5.9+
- **Framework:** SwiftUI
- **Architecture:** MVVM
- **Min iOS:** 16.0
- **Target Device:** iPhone 17 Pro (also works on iPhone 14+)

## 运行项目

### 方式一：使用 Xcode (推荐)

1. 安装 Xcode from Mac App Store (免费)
2. 打开 `InsightSphere.xcodeproj`
3. 选择 iPhone 17 Pro 模拟器
4. 按 Command + R 运行

### 方式二：命令行

```bash
cd InsightSphereApp
xcodebuild -scheme InsightSphere -destination 'platform=iOS Simulator,name=iPhone 17 Pro'
```

## 功能特性 (Phase 1)

- ✅ Progressive Disclosure (3-layer)
  - Layer 1: 标题 + TL;DR (始终可见)
  - Layer 2: 核心洞察 (可展开/折叠)
  - Layer 3: 深度解读 (可展开/折叠)

- ✅ 流畅动画
  - 展开/折叠动画
  - Spring 效果
  - 平滑过渡

- ✅ 丰富格式
  - 彩色提示框 (蓝/黄/绿/红/紫)
  - 对比表格
  - 列表和引用
  - Emoji 支持

- ✅ Tab 切换
  - Julie Zhuo (Product & Leadership)
  - a16z (Business & Strategy)

- ✅ 设计系统
  - Morandi 蓝主题色 (#7DB0C8)
  - SF Pro 字体 (中英文混排)
  - 一致的间距和圆角

## 下一步 (Phase 2-4)

- [ ] 完整 App 流程 (欢迎页、个性化、设置等)
- [ ] 后端 API 集成
- [ ] 内容自动化pipeline
- [ ] 双语支持 (i18n)
- [ ] 云端部署

## 设计规范

### 颜色
- Primary: `#7DB0C8` (浅蓝色)
- Background: `#FFFFFF` (白色)
- Text: `#1D1D1F` (黑色)
- Secondary Text: `#6E6E73` (灰色)

### 字体
- Display: SF Pro Display (Bold)
- Body: SF Pro Text (Regular)
- 支持中英文混排

### 圆角
- Cards: 16pt
- Buttons: 12pt
- Tags: 20pt (pill shape)

## 联系方式

如有问题，请查看 PRD.md 或 Prompt.md
