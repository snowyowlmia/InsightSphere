# 🔧 Xcode LLDB 调试器崩溃问题解决方案

## 🐛 问题描述

```
The LLDB RPC server has crashed.
Message from debugger: The LLDB RPC server has crashed.
Domain: IDEDebugSessionErrorDomain
Code: 20
```

这是 Xcode 调试器的问题，**不是你的代码问题**！

---

## ✅ 已执行的修复步骤

我已经帮你执行了以下清理操作：

1. ✅ 清理了 LLDB 调试器进程
2. ✅ 清理了应用进程
3. ✅ 清理了 DerivedData
4. ✅ 关闭了所有模拟器
5. ✅ 清理了 Xcode 缓存
6. ✅ 清理了 LLDB 崩溃日志

---

## 🎯 现在请按以下步骤操作

### 方案 1: 重新启动 Xcode（推荐）⭐

1. **完全退出 Xcode**
   ```
   Cmd + Q
   ```

2. **等待 3-5 秒**

3. **重新打开 Xcode**
   ```
   open /Users/yululiu/Documents/InsightSphere/XCode/InsightSphere/InsightSphere.xcodeproj
   ```

4. **清理构建**
   ```
   Cmd + Shift + K
   ```

5. **重新运行**
   ```
   Cmd + R
   ```

---

### 方案 2: 使用真机测试（推荐）⭐⭐

LLDB 崩溃通常在模拟器上更容易发生，真机测试更稳定。

1. **连接你的 iPhone**

2. **在 Xcode 顶部选择你的 iPhone**
   - 点击设备选择器
   - 选择你的 iPhone（不是模拟器）

3. **运行应用**
   ```
   Cmd + R
   ```

**优势**：
- ✅ 更稳定，不容易崩溃
- ✅ 可以测试真实的 Google 登录体验
- ✅ 性能更好

---

### 方案 3: 不使用调试器运行

如果调试器继续崩溃，可以不使用调试器：

1. **在 Xcode 中**：
   - Product → Scheme → Edit Scheme
   - 选择 "Run"
   - Info 标签
   - Debug executable: **取消勾选**

2. **运行应用**
   ```
   Cmd + R
   ```

这样应用会直接运行，不会启动调试器。

---

## 🔍 验证问题是否解决

### 成功的标志：

1. **应用成功启动** ✅
2. **看到登录界面** ✅
3. **可以点击按钮** ✅
4. **没有崩溃** ✅

### 检查控制台日志：

即使没有调试器，你仍然可以在 Xcode 控制台看到日志：
```
✅ Google Sign-In 已配置，Client ID: 829589228131-d0acco2...
```

---

## 🆘 如果问题仍然存在

### 选项 1: 重启 Mac

有时候系统进程卡住了，重启可以解决：
```bash
重启 Mac → 重新打开 Xcode → Cmd + R
```

### 选项 2: 更新 Xcode

检查是否有 Xcode 更新：
1. App Store → 更新
2. 查找 Xcode 更新

### 选项 3: 使用 Release 模式运行

1. Xcode → Product → Scheme → Edit Scheme
2. Run → Build Configuration → 选择 **Release**
3. Cmd + R

Release 模式不使用调试器，更稳定。

---

## 💡 为什么会发生这个问题？

LLDB 调试器崩溃通常由以下原因引起：

1. **Xcode 缓存损坏** - DerivedData 损坏
2. **调试器进程冲突** - 多个调试器进程同时运行
3. **模拟器状态异常** - 模拟器缓存问题
4. **内存不足** - 系统资源不足
5. **Xcode 版本问题** - 需要更新

**重要**：这不是你的代码问题，是 Xcode 的工具链问题。

---

## 🎯 推荐的测试方式

基于你的情况，我推荐：

### 最佳方案：使用真机测试 ⭐⭐⭐

```
1. 连接 iPhone
2. 选择 iPhone 作为目标设备
3. Cmd + R 运行
4. 测试 Google 登录
```

**为什么推荐真机？**
- ✅ 更稳定，不容易崩溃
- ✅ 真实的 Google 登录体验
- ✅ 可以测试网络连接（使用 Mac IP: 192.168.86.34）
- ✅ 性能更好

---

## 📝 快速命令

如果需要再次清理，运行这个脚本：
```bash
bash /Users/yululiu/Documents/InsightSphere/fix_xcode_debugger.sh
```

或者手动清理：
```bash
# 清理调试器进程
killall -9 lldb-rpc-server
killall -9 debugserver

# 清理 DerivedData
rm -rf ~/Library/Developer/Xcode/DerivedData

# 关闭所有模拟器
xcrun simctl shutdown all
```

---

## ✅ 总结

1. ✅ **已执行清理**：我已经清理了所有相关进程和缓存
2. 🎯 **下一步**：完全退出 Xcode，重新打开，然后 Cmd + R
3. ⭐ **推荐**：使用真机测试，更稳定
4. 💡 **重要**：这不是代码问题，是 Xcode 工具问题

---

**现在请完全退出 Xcode (Cmd + Q)，然后重新打开并运行！** 🚀

如果使用真机测试，记得：
- iPhone 和 Mac 在同一 WiFi
- 后端使用 Mac IP: 192.168.86.34
- 这个配置我已经完成了！
