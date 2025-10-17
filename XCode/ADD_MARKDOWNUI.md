# 如何添加 MarkdownUI 到 Xcode 项目

## 方法 1: Xcode GUI（推荐）

### 步骤：

1. **打开项目**
   ```bash
   open /Users/yululiu/Documents/InsightSphere/XCode/InsightSphere/InsightSphere.xcodeproj
   ```

2. **添加 Swift Package**
   - 在 Xcode 左侧项目导航器中，点击蓝色的 `InsightSphere` 项目图标
   - 选择项目设置（顶部的 `PROJECT` 部分）
   - 点击顶部的 `Package Dependencies` 标签
   - 点击左下角的 `+` 按钮

3. **配置 MarkdownUI Package**
   - 在搜索框中输入：`https://github.com/gonzalezreal/swift-markdown-ui`
   - 点击 `Add Package`
   - 在弹出的版本选择窗口中：
     - Dependency Rule: `Up to Next Major Version`
     - Version: `2.0.0` (或最新版本)
   - 点击 `Add Package`

4. **选择目标**
   - 在弹出的目标选择窗口中，确保勾选 `InsightSphere` target
   - 确保 `MarkdownUI` 库被勾选
   - 点击 `Add Package`

5. **等待下载**
   - Xcode 会自动下载并集成 package
   - 等待左上角的进度条完成

6. **验证安装**
   - 打开 `InsightDetailView.swift`
   - 确认 `import MarkdownUI` 不再报错
   - Build 项目（⌘+B）确认编译成功

---

## 方法 2: 命令行（高级用户）

如果你想使用命令行，可以运行以下脚本：

```bash
cd /Users/yululiu/Documents/InsightSphere/XCode/InsightSphere
xcodebuild -resolvePackageDependencies -project InsightSphere.xcodeproj -scheme InsightSphere
```

但是，**首次添加 package 必须手动在 Xcode 中操作**，因为需要修改 `project.pbxproj` 文件。

---

## 方法 3: 手动编辑 project.pbxproj（不推荐）

这个方法容易出错，建议使用方法 1。

---

## Package 信息

- **GitHub**: https://github.com/gonzalezreal/swift-markdown-ui
- **版本**: 2.4.0 (最新稳定版)
- **最低 iOS 版本**: iOS 15.0+
- **SwiftUI**: 是

---

## 常见问题

### Q: 添加后仍然报错 "No such module 'MarkdownUI'"

**解决方法**:
1. Clean Build Folder: `⌘ + Shift + K`
2. 删除 DerivedData:
   ```bash
   rm -rf ~/Library/Developer/Xcode/DerivedData
   ```
3. 重启 Xcode
4. 重新 Build: `⌘ + B`

### Q: Package 下载失败

**解决方法**:
1. 检查网络连接
2. 清除 Package Cache:
   ```bash
   rm -rf ~/Library/Caches/org.swift.swiftpm
   ```
3. 在 Xcode 中重试：File → Packages → Reset Package Caches

### Q: 版本冲突

**解决方法**:
- 确保使用 `2.0.0` 或更高版本
- 检查 iOS Deployment Target 是否设置为 15.0+

---

## 验证成功

成功添加后，你应该能在项目中看到：

1. **Project Navigator** (左侧栏):
   - 在 `Package Dependencies` 下看到 `swift-markdown-ui`

2. **Package Dependencies** 标签:
   - 显示 `MarkdownUI` 及其版本号

3. **Build Phases**:
   - 在 `Link Binary With Libraries` 中看到 `MarkdownUI`

4. **代码中**:
   - `import MarkdownUI` 不再报错
   - 可以使用 `Markdown()` 组件

---

## 下一步

添加成功后，你可以在 SwiftUI 中这样使用：

```swift
import SwiftUI
import MarkdownUI

struct ExampleView: View {
    let markdownContent = """
    # Hello World

    This is **bold** and this is *italic*.

    - Item 1
    - Item 2
    """

    var body: some View {
        ScrollView {
            Markdown(markdownContent)
                .padding()
        }
    }
}
```

---

**如果遇到问题，请查看 Xcode 的 Report Navigator (⌘+9) 中的错误详情。**
