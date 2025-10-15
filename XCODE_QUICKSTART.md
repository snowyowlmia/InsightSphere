# Xcode 快速启动指南

## 方法 1: 创建新的 Xcode 项目（推荐）

### 步骤 1: 打开 Xcode
```bash
open -a Xcode
```

### 步骤 2: 创建新项目
1. 点击 **"Create New Project"** 或 `File → New → Project`
2. 选择 **iOS** → **App**
3. 点击 **Next**

### 步骤 3: 配置项目信息
```
Product Name: InsightSphere
Team: (选择你的 Apple Developer 账号，或者选 "None")
Organization Identifier: com.insightsphere
Bundle Identifier: com.insightsphere.InsightSphere
Interface: SwiftUI ✓
Language: Swift ✓
Storage: None
☐ Include Tests (暂时不勾选)
```
点击 **Next**

### 步骤 4: 选择保存位置
```
导航到: /Users/yululiu/Documents/InsightSphere/
文件夹名: InsightSphereXcode (建议使用新文件夹名避免冲突)
```
点击 **Create**

### 步骤 5: 删除默认文件
在 Xcode 左侧的 Project Navigator 中：
- 右键点击 `ContentView.swift` → **Delete** → **Move to Trash**
- 右键点击 `InsightSphereApp.swift` → **Delete** → **Move to Trash**

### 步骤 6: 添加我们的代码文件

**方式 A: 拖拽文件夹（推荐）**
1. 打开 Finder，导航到 `/Users/yululiu/Documents/InsightSphere/InsightSphereApp/`
2. 选择以下文件夹和文件：
   - `Models/` 文件夹
   - `ViewModels/` 文件夹
   - `Views/` 文件夹
   - `Utils/` 文件夹
   - `Data/` 文件夹
   - `InsightSphereApp.swift` 文件
3. 拖拽到 Xcode 左侧的 `InsightSphere` 项目图标上
4. 在弹出的对话框中：
   - ✓ **Copy items if needed**
   - ✓ **Create groups**
   - ✓ **InsightSphere** (Target)
5. 点击 **Finish**

**方式 B: 使用 File → Add Files（备选）**
1. 在 Xcode 中，选择 `File → Add Files to "InsightSphere"...`
2. 导航到 `/Users/yululiu/Documents/InsightSphere/InsightSphereApp/`
3. 按住 Command 键，选择所有文件夹和 `InsightSphereApp.swift`
4. 确保勾选：
   - ✓ **Copy items if needed**
   - ✓ **Create groups**
   - ✓ **InsightSphere** (Add to targets)
5. 点击 **Add**

### 步骤 7: 运行应用
1. 在 Xcode 顶部，选择模拟器：**iPhone 15 Pro**
2. 按 `Command + R` 或点击 ▶️ **Run** 按钮
3. 等待编译完成，应用会在模拟器中启动

---

## 方法 2: 使用 Xcode Preview（快速预览单个视图）

如果你只想快速查看某个页面的效果，可以使用 Preview：

### 步骤 1: 打开任意 Swift 文件
```bash
open -a Xcode /Users/yululiu/Documents/InsightSphere/InsightSphereApp/Views/Home/HomeView.swift
```

### 步骤 2: 创建临时项目（如果 Xcode 提示）
- 选择 **"Create a new temporary project"**
- 这会创建一个临时项目用于预览

### 步骤 3: 查看 Preview
1. 在 Xcode 右上角，点击 **Resume** 按钮（或按 `Option + Command + P`）
2. Preview 会显示在右侧面板
3. 你可以与 Preview 交互（点击按钮、输入文字等）

### 步骤 4: 查看其他页面
在左侧 Project Navigator 中点击其他文件：
- `MainTabView.swift` - 查看完整的底部导航
- `VaultView.swift` - 查看收藏夹页面
- `SettingsView.swift` - 查看设置页面

---

## 方法 3: 使用命令行构建（高级）

如果你想自动化创建项目：

```bash
cd /Users/yululiu/Documents/InsightSphere

# 创建 Xcode 项目目录
mkdir -p InsightSphereXcode/InsightSphere

# 复制代码文件
cp -r InsightSphereApp/* InsightSphereXcode/InsightSphere/

# 创建 Xcode 项目配置
# (需要手动在 Xcode 中创建)
```

---

## 常见问题解决

### ❌ 错误: "No such module 'SwiftUI'"
**解决方案**:
- 确保 Deployment Target 是 iOS 17.0 或更高
- 在 Xcode 中：Project Settings → General → Deployment Info → iOS 17.0

### ❌ 错误: "Cannot find 'Color' in scope"
**解决方案**:
- 确保所有文件都添加到了 Target
- 右键文件 → Show File Inspector → Target Membership → 勾选 InsightSphere

### ❌ Preview 不显示
**解决方案**:
1. 按 `Command + Option + P` 刷新 Preview
2. 如果还是不行，清理构建：`Command + Shift + K`
3. 重新构建：`Command + B`

### ❌ 编译错误: "Cannot find type 'X' in scope"
**解决方案**:
- 检查文件是否正确导入到项目
- 确保所有依赖的文件都存在（Models, ViewModels, Utils）

---

## 项目结构预览

成功添加后，你的项目结构应该是：

```
InsightSphere (项目)
├── InsightSphereApp.swift
├── Models/
│   ├── Insight.swift
│   ├── InsightSummary.swift
│   └── Collection.swift
├── ViewModels/
│   ├── HomeViewModel.swift
│   ├── HistoryViewModel.swift
│   ├── VaultViewModel.swift
│   └── SettingsViewModel.swift
├── Views/
│   ├── MainTabView.swift
│   ├── Home/
│   │   └── HomeView.swift
│   ├── History/
│   │   └── HistoryView.swift
│   ├── Vault/
│   │   └── VaultView.swift
│   ├── Settings/
│   │   └── SettingsView.swift
│   ├── InsightDetailView.swift
│   └── Components/
│       ├── InsightListItem.swift
│       ├── ContentBlockView.swift
│       └── CalloutView.swift
├── Utils/
│   └── DesignSystem.swift
└── Data/
    └── StaticInsights.swift
```

---

## 测试检查清单

运行应用后，检查以下功能：

### Home 页面 ✓
- [ ] 能看到 "Generate Insights" 标题
- [ ] 能看到 URL 输入框
- [ ] 能看到蓝色的 "Generate Insights" 按钮
- [ ] 能看到 4 个 Featured Collections 卡片
- [ ] 卡片有渐变背景和图标

### 底部导航栏 ✓
- [ ] 能看到 4 个 Tab：Home, History, Vault, Settings
- [ ] 点击不同 Tab 会切换页面
- [ ] 当前 Tab 是蓝色高亮（Morandi Blue #6B8DAA）
- [ ] 未选中的 Tab 是灰色

### History 页面 ✓
- [ ] 显示空状态（时钟图标 + "No History Yet"）

### Vault 页面 ✓
- [ ] 显示空状态（书签图标 + "No Saved Insights"）

### Settings 页面 ✓
- [ ] 显示用户头像（带首字母缩写）
- [ ] 显示用户名和邮箱
- [ ] 显示订阅状态（Free）
- [ ] 能看到 Language, Notifications 设置项
- [ ] 能看到 About, Terms, Privacy 链接
- [ ] 能看到红色的 Sign Out 按钮

### 设计系统 ✓
- [ ] 主题色是 Morandi Blue (#6B8DAA)
- [ ] 背景是浅灰色 (#F0F4F8)
- [ ] 卡片有圆角和阴影
- [ ] 字体清晰易读

---

## 下一步

运行成功后，你可以：

1. **测试交互**：点击不同的按钮和输入框
2. **查看 Preview**：在 Xcode 中打开不同的 Swift 文件查看 Preview
3. **修改代码**：尝试修改颜色、文字等，实时看到效果
4. **准备后端集成**：代码已经为 API 调用预留了位置（标记为 TODO）

---

需要帮助？参考：
- [iOS_MVP_COMPLETE.md](iOS_MVP_COMPLETE.md) - 完整功能说明
- [InsightSphereApp/MVP_SETUP.md](InsightSphereApp/MVP_SETUP.md) - 详细设置指南
- [CLAUDE.md](CLAUDE.md) - 完整项目上下文
