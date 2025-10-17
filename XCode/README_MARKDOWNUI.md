# ❌ 问题：No such module 'MarkdownUI'

## ✅ 快速解决（3 分钟）

### 步骤 1: 打开项目
```bash
open /Users/yululiu/Documents/InsightSphere/XCode/InsightSphere/InsightSphere.xcodeproj
```

### 步骤 2: 添加 Package（在 Xcode 中）
1. 点击左侧蓝色的 **InsightSphere** 项目图标
2. 点击顶部的 **Package Dependencies** 标签
3. 点击左下角的 **+** 按钮
4. 输入 URL: `https://github.com/gonzalezreal/swift-markdown-ui`
5. 点击 **Add Package**
6. 选择版本 **2.0.0**，点击 **Add Package**
7. 勾选 **InsightSphere** target 和 **MarkdownUI** 库
8. 点击 **Add Package**
9. 等待下载完成（~10-30 秒）

### 步骤 3: Build 项目
按 `⌘ + B` 编译项目

### 步骤 4: 如果仍然报错
```bash
# Clean Build Folder
按 ⌘ + Shift + K

# 或者删除缓存
rm -rf ~/Library/Developer/Xcode/DerivedData

# 然后重新 Build
按 ⌘ + B
```

---

## 📚 详细文档

- **完整指南**: [MARKDOWNUI_SETUP_GUIDE.md](./MARKDOWNUI_SETUP_GUIDE.md)
- **自动化脚本**: [add_markdownui.sh](./add_markdownui.sh)
- **额外说明**: [ADD_MARKDOWNUI.md](./ADD_MARKDOWNUI.md)

---

## 🆘 需要帮助？

如果以上步骤无法解决问题，请查看详细指南或提供以下信息：

```bash
# Xcode 版本
xcodebuild -version

# Swift 版本
swift --version

# 完整错误信息（在 Xcode 的 Report Navigator 中查看）
```

---

**Package 信息**:
- GitHub: https://github.com/gonzalezreal/swift-markdown-ui
- 最低 iOS: 15.0
- 当前版本: 2.4.0
