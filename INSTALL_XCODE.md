# Xcode 安装指南

## 当前状态
✗ Xcode 未安装（仅有 Command Line Tools）

---

## 方法 1: 从 App Store 安装 Xcode（推荐）

### 步骤 1: 打开 App Store
1. 按 `Command + Space` 打开 Spotlight
2. 输入 "App Store" 并回车
3. 或者点击 Dock 栏中的 App Store 图标

### 步骤 2: 搜索并安装
1. 在 App Store 搜索栏输入 **"Xcode"**
2. 点击 **"Get"** 或 **"Install"** 按钮
3. 输入 Apple ID 密码（如果需要）

### 步骤 3: 等待下载
- **文件大小**: 约 7-8 GB
- **下载时间**: 根据网速，可能需要 30-60 分钟
- **建议**: 连接稳定的 Wi-Fi，保持 Mac 接电

### 步骤 4: 首次启动
1. 下载完成后，在 Applications 中打开 Xcode
2. 同意许可协议
3. 等待 Xcode 安装额外组件（约 5-10 分钟）

### 步骤 5: 验证安装
打开终端运行：
```bash
xcode-select --install  # 如果提示已安装则跳过
xcodebuild -version      # 应该显示版本号
```

---

## 方法 2: 使用浏览器预览 UI（临时方案）

在等待 Xcode 安装时，你可以：

### 选项 A: 查看代码和文档
```bash
# 打开 Visual Studio Code 或其他编辑器查看代码
open -a "Visual Studio Code" /Users/yululiu/Documents/InsightSphere/InsightSphereApp/

# 查看设计系统
open /Users/yululiu/Documents/InsightSphere/InsightSphereApp/Utils/DesignSystem.swift

# 查看主视图
open /Users/yululiu/Documents/InsightSphere/InsightSphereApp/Views/Home/HomeView.swift
```

### 选项 B: 查看现有的 HTML 原型
我们之前创建的 HTML 原型展示了类似的 UI：
```bash
open /Users/yululiu/Documents/InsightSphere/web-preview.html
```

### 选项 C: 查看设计参考
```bash
open /Users/yululiu/Documents/InsightSphere/Samplepages/4mainpage.html
open /Users/yululiu/Documents/InsightSphere/Samplepages/5insights.html
```

---

## 方法 3: 使用在线 Swift Playground（受限）

如果你有 Apple Developer 账号：
1. 访问 https://developer.apple.com/swift-playgrounds/
2. 下载 Swift Playgrounds for Mac
3. 可以运行简单的 SwiftUI 代码片段

---

## iOS 模拟器预期效果

安装 Xcode 后运行应用，你将看到：

### 首屏（Home）
```
┌─────────────────────────┐
│   InsightSphere    ⚙️  │
├─────────────────────────┤
│                         │
│  Generate Insights      │
│  ┌───────────────────┐  │
│  │ 🔗 [URL input]   │  │
│  └───────────────────┘  │
│  ┌───────────────────┐  │
│  │ ✨ Generate      │  │ ← Morandi Blue (#6B8DAA)
│  └───────────────────┘  │
│                         │
│  Featured Collections   │
│  ┌─────┐  ┌─────┐      │
│  │ AI  │  │Prod │      │
│  │ 🧠  │  │ 💡  │      │
│  └─────┘  └─────┘      │
│  ┌─────┐  ┌─────┐      │
│  │Start│  │Dsgn │      │
│  │ 🚀  │  │ 🎨  │      │
│  └─────┘  └─────┘      │
│                         │
├─────────────────────────┤
│ 🏠  🕐  📑  ⚙️         │ ← Bottom Tab Bar
│Home Hist Vault Settings│
└─────────────────────────┘
```

### 底部导航切换
- **Home**: URL 输入 + Collections
- **History**: 生成历史（空状态：时钟图标）
- **Vault**: 收藏夹（空状态：书签图标 + "X/10 Favorites" 横幅）
- **Settings**: 用户设置（头像 + 订阅信息）

---

## 预计 Xcode 安装后的步骤

1. **打开 Xcode**
2. **创建新项目**：File → New → Project → iOS App
3. **配置**：
   - Product Name: InsightSphere
   - Interface: SwiftUI
   - Language: Swift
4. **添加代码**：将 `InsightSphereApp/` 文件夹拖入项目
5. **运行**：Command + R

详细步骤参考：[XCODE_QUICKSTART.md](XCODE_QUICKSTART.md)

---

## 项目文件已准备就绪 ✓

所有代码文件已经创建并放在：
```
/Users/yululiu/Documents/InsightSphere/InsightSphereApp/
```

包含：
- ✓ 20 个 Swift 文件
- ✓ 完整的 Morandi Blue 设计系统
- ✓ 4 个主视图（Home, History, Vault, Settings）
- ✓ 底部标签栏导航
- ✓ 所有 ViewModels 和数据模型
- ✓ 可复用组件

只需要 Xcode 来运行和预览！

---

## 替代：等待 Xcode 时可以做的事

### 1. 规划后端架构
- 阅读 [CLAUDE.md](CLAUDE.md) 中的数据库设计
- 规划 API 端点
- 准备 Supabase 账号

### 2. 准备内容
- 整理更多的 YouTube 视频链接
- 准备 Featured Collections 的内容
- 规划分类体系

### 3. 测试现有原型
```bash
# 打开 HTML 原型查看交互
open /Users/yululiu/Documents/InsightSphere/web-preview.html
```

### 4. 查看项目文档
```bash
# 查看完整项目状态
open /Users/yululiu/Documents/InsightSphere/iOS_MVP_COMPLETE.md

# 查看项目路线图
open /Users/yululiu/Documents/InsightSphere/PROJECT_ROADMAP.md
```

---

## 需要帮助？

如果 Xcode 安装遇到问题：
1. 确保有足够的磁盘空间（至少 20GB）
2. 确保 macOS 版本兼容（建议 macOS 14+）
3. 检查网络连接是否稳定
4. 如果下载中断，可以重新点击 Install

---

**当前状态**: ⏳ 等待 Xcode 安装

**下一步**: 安装完成后，按照 [XCODE_QUICKSTART.md](XCODE_QUICKSTART.md) 的步骤创建项目并运行
