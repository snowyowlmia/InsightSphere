#!/bin/bash

# ==========================================
# 清理 Xcode 缓存并重新编译
# ==========================================

PROJECT_DIR="/Users/yululiu/Documents/InsightSphere/XCode/InsightSphere"
PROJECT_FILE="$PROJECT_DIR/InsightSphere.xcodeproj"

echo "🧹 开始清理 Xcode 缓存..."
echo ""

# 1. 删除 DerivedData
echo "1️⃣  删除 DerivedData..."
rm -rf ~/Library/Developer/Xcode/DerivedData
echo "   ✅ DerivedData 已删除"
echo ""

# 2. 删除 Package 缓存
echo "2️⃣  删除 Swift Package 缓存..."
rm -rf ~/Library/Caches/org.swift.swiftpm
echo "   ✅ Package 缓存已删除"
echo ""

# 3. Clean build folder
echo "3️⃣  清理 build 文件夹..."
cd "$PROJECT_DIR"
xcodebuild clean -project InsightSphere.xcodeproj -scheme InsightSphere 2>&1 | grep -v "note:"
echo "   ✅ Build 文件夹已清理"
echo ""

# 4. 重新 resolve packages
echo "4️⃣  重新解析 Swift Packages..."
xcodebuild -resolvePackageDependencies -project InsightSphere.xcodeproj -scheme InsightSphere 2>&1 | grep -v "note:"
echo "   ✅ Packages 已解析"
echo ""

# 5. Build project
echo "5️⃣  开始编译项目..."
xcodebuild -project InsightSphere.xcodeproj -scheme InsightSphere build 2>&1 | tee /tmp/xcode_build.log | grep -E "(error:|warning:|BUILD)"
echo ""

# 检查是否成功
if grep -q "BUILD SUCCEEDED" /tmp/xcode_build.log; then
    echo "🎉 编译成功！"
    echo ""
    echo "✅ 所有错误已修复"
else
    echo "⚠️  编译失败，请查看详细日志："
    echo "   cat /tmp/xcode_build.log"
    echo ""
    echo "或者在 Xcode 中查看错误详情"
fi

echo ""
echo "📝 提示："
echo "   - 如果仍有错误，请重启 Xcode"
echo "   - 在 Xcode 中按 ⌘ + Shift + K (Clean Build Folder)"
echo "   - 然后按 ⌘ + B (Build)"
echo ""
