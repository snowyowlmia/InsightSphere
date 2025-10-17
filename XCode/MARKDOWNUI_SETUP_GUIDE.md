# MarkdownUI 安装指南（图文版）

## 📱 问题描述
在 `InsightDetailView.swift` 文件中，`import MarkdownUI` 报错：
```
error: No such module 'MarkdownUI'
```

## ✅ 解决方案：添加 Swift Package Dependency

---

## 🎯 快速开始（推荐）

### 方法 A：使用自动化脚本

```bash
cd /Users/yululiu/Documents/InsightSphere/XCode
./add_markdownui.sh
```

然后按照屏幕提示在 Xcode 中操作即可。

---

## 📝 手动操作步骤（详细版）

### Step 1: 打开项目

```bash
open /Users/yululiu/Documents/InsightSphere/XCode/InsightSphere/InsightSphere.xcodeproj
```

或者在 Xcode 中：`File → Open` → 选择 `InsightSphere.xcodeproj`

---

### Step 2: 进入 Package Dependencies 设置

1. **点击项目图标**
   - 在左侧 Project Navigator（文件树）中
   - 点击最顶部的蓝色 `InsightSphere` 图标
   - ⚠️ 不是点击文件夹，而是项目本身

2. **选择 Package Dependencies 标签**
   - 在中间主窗口的顶部
   - 你会看到：`Info`, `Build Settings`, `Package Dependencies`, `Swift Packages` 等标签
   - 点击 `Package Dependencies` 标签

---

### Step 3: 添加新 Package

1. **点击 + 按钮**
   - 在 Package Dependencies 列表的左下角
   - 有一个小的 `+` 按钮
   - 点击后会弹出搜索窗口

2. **输入 Package URL**
   - 在搜索框中粘贴：
     ```
     https://github.com/gonzalezreal/swift-markdown-ui
     ```
   - 按回车或点击右侧的放大镜按钮

3. **等待搜索完成**
   - Xcode 会联网获取 package 信息
   - 可能需要 5-10 秒

---

### Step 4: 选择版本

弹出的对话框中：

- **Dependency Rule**: 选择 `Up to Next Major Version`
- **Version/Range**: 输入 `2.0.0` 或选择最新版本
- 点击右下角的 **`Add Package`** 按钮

---

### Step 5: 选择 Target

在新弹出的目标选择窗口中：

- ✅ 确保勾选了 `InsightSphere` （应用的主 target）
- ✅ 确保 `MarkdownUI` 库被勾选（在右侧列表中）
- ❌ 不需要勾选 `InsightSphereTests` 和 `InsightSphereUITests`（除非你要在测试中使用）

点击右下角的 **`Add Package`** 按钮

---

### Step 6: 等待下载

- Xcode 会自动下载并集成 package
- 左上角会显示进度条："Fetching Package Dependencies..."
- 通常需要 10-30 秒
- 完成后，左侧 Project Navigator 中会出现 `Package Dependencies` 分组

---

### Step 7: 验证安装

#### 7.1 检查 Project Navigator

左侧文件树中应该出现：
```
InsightSphere
├── InsightSphere/
├── InsightSphereTests/
├── InsightSphereUITests/
└── Package Dependencies/
    └── swift-markdown-ui
        └── MarkdownUI
```

#### 7.2 Build 项目

- 按快捷键：`⌘ + B`
- 或点击菜单：`Product → Build`
- 等待编译完成

#### 7.3 检查 `InsightDetailView.swift`

- 打开文件：`InsightSphere/Views/InsightDetailView.swift`
- 第 2 行的 `import MarkdownUI` 应该不再报错
- 如果还有错误，继续下一步清理缓存

---

## 🧹 清理缓存（如果仍然报错）

### 方法 1: Xcode 菜单

```
Product → Clean Build Folder (⌘ + Shift + K)
```

然后重新 Build：
```
Product → Build (⌘ + B)
```

---

### 方法 2: 重置 Package 缓存

```
File → Packages → Reset Package Caches
```

等待完成后，再次 Build

---

### 方法 3: 删除 DerivedData（终极方案）

```bash
# 关闭 Xcode
# 然后在终端运行：
rm -rf ~/Library/Developer/Xcode/DerivedData

# 重新打开 Xcode
open /Users/yululiu/Documents/InsightSphere/XCode/InsightSphere/InsightSphere.xcodeproj

# Build 项目
```

在 Xcode 中：`Product → Build (⌘ + B)`

---

## ✅ 成功标志

安装成功后，你应该看到：

### 1. 文件树中有 Package Dependencies
```
Package Dependencies/
└── swift-markdown-ui
```

### 2. Package Dependencies 标签显示
```
Package                       | Version
------------------------------|--------
swift-markdown-ui            | 2.4.0
```

### 3. Build Phases 中有链接
- 点击项目 → 选择 Target → Build Phases
- 在 `Link Binary With Libraries` 中应该看到：
  ```
  MarkdownUI.framework
  ```

### 4. 代码不报错
```swift
import MarkdownUI  // ✅ 不再报错
```

---

## 🎨 使用示例

安装成功后，你可以在 SwiftUI 中使用 `Markdown` 组件：

```swift
import SwiftUI
import MarkdownUI

struct MyView: View {
    let content = """
    # Hello World

    This is **bold** and *italic* text.

    - List item 1
    - List item 2

    > A beautiful quote
    """

    var body: some View {
        ScrollView {
            Markdown(content)
                .padding()
        }
    }
}
```

---

## 🐛 常见错误及解决

### Error 1: "No such module 'MarkdownUI'"

**原因**: Package 未正确添加或缓存问题

**解决**:
1. 确认 Package Dependencies 中有 `swift-markdown-ui`
2. Clean Build Folder (`⌘ + Shift + K`)
3. Reset Package Caches (`File → Packages → Reset Package Caches`)
4. 重新 Build (`⌘ + B`)

---

### Error 2: "Failed to resolve dependencies"

**原因**: 网络问题或 GitHub 访问受限

**解决**:
1. 检查网络连接
2. 尝试使用 VPN
3. 检查 GitHub 是否可访问：`ping github.com`
4. 清除缓存：
   ```bash
   rm -rf ~/Library/Caches/org.swift.swiftpm
   ```

---

### Error 3: "Minimum deployment target is iOS 15.0"

**原因**: MarkdownUI 需要 iOS 15.0+

**解决**:
1. 点击项目 → 选择 Target → General
2. 在 `Deployment Info` 中
3. 将 `Minimum Deployments` 设置为 `iOS 15.0` 或更高

---

## 📚 参考资料

- **MarkdownUI GitHub**: https://github.com/gonzalezreal/swift-markdown-ui
- **文档**: https://github.com/gonzalezreal/swift-markdown-ui/blob/main/README.md
- **示例**: https://github.com/gonzalezreal/swift-markdown-ui/tree/main/Examples

---

## 🆘 还是不行？

如果按照上述步骤仍然无法解决，请检查：

1. **Xcode 版本**
   ```bash
   xcodebuild -version
   ```
   应该是 Xcode 14.0 或更高

2. **Swift 版本**
   ```bash
   swift --version
   ```
   应该是 Swift 5.7 或更高

3. **项目配置**
   - 确保 iOS Deployment Target ≥ 15.0
   - 确保 Build Settings 中 `Build Libraries for Distribution` = NO

4. **查看完整错误日志**
   - 打开 Report Navigator (`⌘ + 9`)
   - 查看详细的编译错误信息

---

**祝你成功！如果还有问题，请附上完整的错误信息。** 🚀
