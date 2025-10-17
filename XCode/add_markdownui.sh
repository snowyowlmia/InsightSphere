#!/bin/bash

# ==========================================
# 自动添加 MarkdownUI 到 Xcode 项目
# ==========================================

set -e  # 遇到错误立即退出

PROJECT_DIR="/Users/yululiu/Documents/InsightSphere/XCode/InsightSphere"
PROJECT_FILE="$PROJECT_DIR/InsightSphere.xcodeproj"
PBXPROJ_FILE="$PROJECT_FILE/project.pbxproj"

echo "🚀 开始添加 MarkdownUI Swift Package..."

# 检查项目是否存在
if [ ! -d "$PROJECT_FILE" ]; then
    echo "❌ 错误：找不到 Xcode 项目文件"
    exit 1
fi

# 备份 project.pbxproj
echo "📦 备份项目文件..."
cp "$PBXPROJ_FILE" "$PBXPROJ_FILE.backup"

# 提示用户手动操作
echo ""
echo "⚠️  注意：Swift Package Manager 需要在 Xcode GUI 中手动添加"
echo ""
echo "请按照以下步骤操作："
echo ""
echo "1. Xcode 已自动打开（如果没有，请手动运行下面的命令）"
echo "   open \"$PROJECT_FILE\""
echo ""
echo "2. 在 Xcode 中："
echo "   - 点击左侧项目导航器中的 'InsightSphere' 项目图标（蓝色）"
echo "   - 选择顶部的 'Package Dependencies' 标签"
echo "   - 点击左下角的 '+' 按钮"
echo ""
echo "3. 添加 Package："
echo "   - 输入 URL: https://github.com/gonzalezreal/swift-markdown-ui"
echo "   - 点击 'Add Package'"
echo "   - 选择版本: 'Up to Next Major Version' (2.0.0)"
echo "   - 点击 'Add Package'"
echo ""
echo "4. 选择目标："
echo "   - 确保勾选 'InsightSphere' target"
echo "   - 勾选 'MarkdownUI' 库"
echo "   - 点击 'Add Package'"
echo ""
echo "5. 等待下载完成"
echo ""
echo "6. Build 项目验证 (⌘+B)"
echo ""

# 打开 Xcode 项目
open "$PROJECT_FILE"

echo "✅ 脚本执行完成。请在 Xcode 中完成手动添加步骤。"
echo ""
echo "如果添加后仍然报错，请运行以下命令清理缓存："
echo ""
echo "  cd \"$PROJECT_DIR\""
echo "  rm -rf ~/Library/Developer/Xcode/DerivedData"
echo "  xcodebuild clean -project InsightSphere.xcodeproj -scheme InsightSphere"
echo ""
