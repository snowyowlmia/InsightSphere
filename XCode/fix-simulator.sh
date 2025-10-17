#!/bin/bash

echo "🔧 修复 Xcode 模拟器启动问题"
echo "================================"

# 1. 关闭模拟器
echo "1️⃣ 关闭所有模拟器..."
killall "Simulator" 2>/dev/null || echo "   模拟器未运行"

# 2. 清理 DerivedData
echo "2️⃣ 清理 DerivedData..."
rm -rf ~/Library/Developer/Xcode/DerivedData/InsightSphere-*
echo "   ✅ DerivedData 已清理"

# 3. 清理模拟器应用数据
echo "3️⃣ 重置模拟器..."
xcrun simctl shutdown all
xcrun simctl erase all
echo "   ✅ 所有模拟器已重置"

# 4. 清理 Xcode 缓存
echo "4️⃣ 清理 Xcode 缓存..."
rm -rf ~/Library/Caches/com.apple.dt.Xcode
echo "   ✅ Xcode 缓存已清理"

echo ""
echo "✅ 清理完成！"
echo ""
echo "📱 下一步："
echo "   1. 在 Xcode 中按 Cmd + Shift + K (Clean Build)"
echo "   2. 按 Cmd + B (Build)"
echo "   3. 按 Cmd + R (Run)"
echo ""
