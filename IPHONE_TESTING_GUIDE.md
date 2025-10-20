# iPhone 真机测试指南

## ✅ 已完成的修复

### 问题：网络连接错误
- **错误信息**：Could not connect to the server
- **原因**：iPhone 上的 localhost 指向的是 iPhone 本身，而不是 Mac
- **解决方案**：使用 Mac 的本地 IP 地址 (192.168.86.34)

### 修改的文件
1. **InsightService.swift** - API 客户端
2. **UserManager.swift** - 认证服务

### 新的网络配置
```swift
// 模拟器使用 localhost
#if targetEnvironment(simulator)
private let baseURL = "http://localhost:3000/api"
#else
// 真机使用 Mac 的 IP 地址
private let baseURL = "http://192.168.86.34:3000/api"
#endif
```

---

## 📱 测试步骤

### 1️⃣ 重新编译并运行

在 Xcode 中：
1. 确保选择了你的 iPhone 设备（不是模拟器）
2. 按 `Cmd + Shift + K` 清理构建
3. 按 `Cmd + R` 运行应用

### 2️⃣ 验证网络连接

**在 iPhone Safari 浏览器中测试**：
1. 打开 Safari
2. 访问：`http://192.168.86.34:3000/health`
3. 如果显示类似以下内容，说明连接正常：
```json
{
  "status": "ok",
  "timestamp": "2025-10-19T06:49:01.677Z",
  "environment": "development",
  "services": {
    "database": true,
    "transcriptService": true
  }
}
```

**如果无法访问**：
- 确认 Mac 和 iPhone 在同一个 WiFi 网络
- 检查 Mac 防火墙设置（系统偏好设置 → 安全性与隐私 → 防火墙）
- 如果防火墙开启，需要允许 Node.js 的入站连接

### 3️⃣ 测试应用登录

1. 启动应用后，点击 **"开发模式登录"** 按钮
   - 这个按钮只在 DEBUG 模式下可见
   - 会自动创建测试用户并登录
2. 应该看到应用切换到主界面（MainTabView）
3. 查看 Settings 页面，确认显示 "dev-user@test.com"

### 4️⃣ 测试视频 Insight 生成

1. 切换到 **Home** 标签
2. 粘贴 YouTube URL：
   ```
   https://www.youtube.com/watch?v=WyJV6VwEGA8
   ```
3. 点击 **"生成 Insights"** 按钮
4. 等待处理（可能需要 30-60 秒）

**预期结果**：
- 加载指示器显示
- 成功后跳转到 Insight 详情页面
- 显示 Layer 1（标题 + TLDR）
- 可展开 Layer 2 和 Layer 3

**如果失败**：
- 查看错误信息
- 在 Xcode 控制台查看详细日志
- 可能的原因：
  - 网络连接问题
  - 后端服务未运行
  - API 响应格式错误

---

## 🔍 常见问题排查

### Q1: Safari 无法访问 http://192.168.86.34:3000/health

**检查 1**：Mac 和 iPhone 是否在同一 WiFi？
```bash
# 在 Mac 终端运行
ifconfig | grep "inet " | grep -v 127.0.0.1
```
确认 IP 地址是 192.168.86.34

**检查 2**：后端是否在运行？
```bash
# 在 Mac 终端运行
curl http://localhost:3000/health
```
应该返回 JSON 响应

**检查 3**：防火墙是否阻止了连接？
- 系统偏好设置 → 安全性与隐私 → 防火墙
- 如果开启，点击"防火墙选项"
- 允许 Node.js 的入站连接

### Q2: 应用启动后看不到"开发模式登录"按钮

**原因**：应用可能使用 Release 模式编译

**解决**：
1. Xcode → Product → Scheme → Edit Scheme
2. 选择 "Run" → "Info" 标签
3. 确认 "Build Configuration" 设置为 **Debug**

### Q3: 点击"开发模式登录"后没有反应

**检查**：
1. Xcode 控制台是否有错误日志
2. 后端服务是否正常运行
3. 网络连接是否正常（先用 Safari 测试 /health 端点）

### Q4: 生成 Insight 时提示"网络错误"

**可能原因**：
1. Mac 的 IP 地址变化了（WiFi 重连后可能改变）
2. 后端服务崩溃了
3. iPhone 切换了 WiFi 网络

**解决**：
1. 重新检测 Mac IP：
```bash
ifconfig | grep "inet " | grep -v 127.0.0.1 | awk '{print $2}' | head -1
```
2. 如果 IP 变了，需要更新代码中的 IP 地址
3. 重启后端服务

---

## 📊 后端服务状态检查

### 检查后端日志
```bash
# 查看后端服务是否在运行
lsof -i :3000
```

### 重启后端服务
```bash
cd /Users/yululiu/Documents/InsightSphere/backend
npm run dev
```

### 测试 API 端点
```bash
# 测试健康检查
curl http://localhost:3000/health

# 测试开发模式登录
curl -X POST http://localhost:3000/api/auth/apple \
  -H "Content-Type: application/json" \
  -d '{"identityToken":"test-token"}'
```

---

## ✅ 成功标准

完整的测试流程应该包括：
1. ✅ Safari 可以访问 http://192.168.86.34:3000/health
2. ✅ 应用启动后显示登录界面
3. ✅ 点击"开发模式登录"后成功切换到主界面
4. ✅ Settings 页面显示用户信息
5. ✅ Home 页面可以粘贴 YouTube URL
6. ✅ 点击"生成 Insights"后成功生成并显示内容
7. ✅ 可以在 Favorites 中保存 Insight
8. ✅ 可以在 Settings 中退出登录

---

## 📝 下一步优化（可选）

### 生产环境部署
当前使用的是开发环境配置（硬编码的 IP 地址）。未来部署到生产环境时：

1. **部署后端到云服务**（Railway / Vercel / Fly.io）
2. **更新 iOS 配置**：
```swift
#if DEBUG
private let baseURL = "http://192.168.86.34:3000/api"  // 开发环境
#else
private let baseURL = "https://api.insightsphere.com/api"  // 生产环境
#endif
```
3. **启用 HTTPS**（生产环境必须）
4. **配置真实的 Apple Sign-In**（替代开发模式登录）

### 真实 Apple Sign-In 配置
如果要启用真正的 Apple 登录：
1. 注册 Apple Developer 账号（$99/年）
2. 在 Apple Developer Portal 创建 App ID
3. 启用 "Sign in with Apple" capability
4. 在 Xcode 中添加 capability
5. 移除开发模式登录按钮

---

## 🎯 当前测试重点

**立即测试**：
1. 重新编译应用（Cmd + R）
2. 在 iPhone 上运行
3. 测试之前失败的视频：https://www.youtube.com/watch?v=WyJV6VwEGA8&t=29s
4. 查看是否能成功生成 Insight

**期望结果**：
- 网络连接成功
- 能够从后端获取数据
- Insight 生成成功并显示
