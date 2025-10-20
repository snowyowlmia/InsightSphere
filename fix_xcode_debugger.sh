#!/bin/bash

echo "🔧 修复 Xcode LLDB 调试器问题"
echo "================================"
echo ""

# 1. 清理调试器进程
echo "1️⃣ 清理调试器进程..."
killall -9 lldb-rpc-server 2>/dev/null
killall -9 debugserver 2>/dev/null
killall -9 com.apple.CoreSimulator.CoreSimulatorService 2>/dev/null
echo "   ✅ 调试器进程已清理"
echo ""

# 2. 清理应用进程
echo "2️⃣ 清理应用进程..."
ps aux | grep -i "InsightSphere" | grep -v grep | awk '{print $2}' | xargs kill -9 2>/dev/null
echo "   ✅ 应用进程已清理"
echo ""

# 3. 清理 Xcode DerivedData
echo "3️⃣ 清理 Xcode DerivedData..."
DERIVED_DATA=~/Library/Developer/Xcode/DerivedData
if [ -d "$DERIVED_DATA" ]; then
    echo "   正在删除: $DERIVED_DATA"
    rm -rf "$DERIVED_DATA"
    echo "   ✅ DerivedData 已清理"
else
    echo "   ℹ️  DerivedData 目录不存在，跳过"
fi
echo ""

# 4. 清理模拟器缓存
echo "4️⃣ 清理模拟器缓存..."
xcrun simctl shutdown all 2>/dev/null
echo "   ✅ 所有模拟器已关闭"
echo ""

# 5. 清理 Xcode 缓存
echo "5️⃣ 清理 Xcode 缓存..."
rm -rf ~/Library/Caches/com.apple.dt.Xcode 2>/dev/null
echo "   ✅ Xcode 缓存已清理"
echo ""

# 6. 清理 lldb 日志
echo "6️⃣ 清理 LLDB 崩溃日志..."
rm -f ~/Library/Logs/DiagnosticReports/lldb-rpc-server*.crash 2>/dev/null
echo "   ✅ LLDB 崩溃日志已清理"
echo ""

echo "================================"
echo "✅ 所有清理工作完成！"
echo ""
echo "📝 下一步操作："
echo "1. 重新打开 Xcode"
echo "2. Cmd + Shift + K (清理构建)"
echo "3. Cmd + R (重新运行)"
echo ""
echo "💡 提示："
echo "如果问题仍然存在，尝试："
echo "• 重启 Mac"
echo "• 更新 Xcode 到最新版本"
echo "• 使用真机测试代替模拟器"
echo ""
