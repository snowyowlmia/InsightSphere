# 认证系统配置和测试指南

**目标**: 配置 Apple Sign-In 并测试完整的认证流程
**预计时间**: 30-45 分钟

---

## 第一步：Apple Developer 账号配置

### 1.1 注册 Apple Developer 账号

**如果你还没有 Apple Developer 账号**:

1. 访问 https://developer.apple.com
2. 点击 "Account"
3. 使用你的 Apple ID 登录
4. 选择注册类型:
   - **个人开发者**: $99/年 (推荐用于 MVP)
   - **企业开发者**: $299/年

**注意**:
- 审核需要 1-2 个工作日
- 支付完成后才能配置 Sign in with Apple
- 可以先用免费账号进行本地测试，但无法发布到 App Store

### 1.2 创建 App ID

1. 登录 https://developer.apple.com/account
2. 点击 "Certificates, Identifiers & Profiles"
3. 点击左侧 "Identifiers"
4. 点击 "+" 按钮创建新的 App ID

**配置项**:
```
Description: InsightSphere
Bundle ID: com.insightsphere.app  (显式 App ID，不要用通配符)
Platform: iOS

Capabilities:
✅ Sign in with Apple (勾选)
```

5. 点击 "Continue" → "Register"

### 1.3 配置 Sign in with Apple

1. 在 Identifiers 列表中，找到刚创建的 `com.insightsphere.app`
2. 点击进入详情页
3. 找到 "Sign in with Apple" 配置
4. 点击 "Edit"
5. 选择 "Enable as a primary App ID"
6. 点击 "Save"

**记录下来**:
```
Bundle ID: com.insightsphere.app
```

---

## 第二步：Xcode 项目配置

### 2.1 打开 Xcode 项目

```bash
cd /Users/yululiu/Documents/InsightSphere/XCode/InsightSphere
open InsightSphere.xcodeproj
```

### 2.2 配置 Signing & Capabilities

1. 在 Xcode 左侧项目导航器中，点击最顶部的 "InsightSphere" 项目文件
2. 选择 "InsightSphere" target (蓝色图标)
3. 点击 "Signing & Capabilities" 标签

**配置 Team**:
```
Automatically manage signing: ✅ (勾选)
Team: 选择你的 Apple Developer 账号
Bundle Identifier: com.insightsphere.app
```

**如果提示 "Failed to register bundle identifier"**:
- 点击 "Try Again"
- 如果还是失败，手动在 Apple Developer 网站创建 Provisioning Profile

### 2.3 添加 Sign in with Apple Capability

1. 在同一个 "Signing & Capabilities" 页面
2. 点击 "+ Capability" 按钮 (左上角)
3. 搜索 "Sign in with Apple"
4. 双击添加

**验证**: 应该看到新的 "Sign in with Apple" 区域出现在页面中

### 2.4 配置 Info.plist (可选，用于自定义)

1. 在项目导航器中找到 `Info.plist`
2. 右键 → "Open As" → "Source Code"
3. 添加以下配置 (可选):

```xml
<key>CFBundleURLTypes</key>
<array>
    <dict>
        <key>CFBundleURLSchemes</key>
        <array>
            <string>com.insightsphere.app</string>
        </array>
    </dict>
</array>
```

---

## 第三步：后端配置

### 3.1 更新 Backend .env 文件

```bash
cd /Users/yululiu/Documents/InsightSphere/backend
nano .env  # 或用你喜欢的编辑器
```

**添加/更新以下内容**:

```bash
# JWT 密钥 (生产环境必须改成强密码)
JWT_SECRET=your-very-secure-random-string-at-least-32-characters-long

# Apple Sign-In 配置
APPLE_CLIENT_ID=com.insightsphere.app

# Google OAuth (暂时可以留空，未来再配置)
GOOGLE_CLIENT_ID=

# 数据库配置 (已有，不需要改)
DB_HOST=localhost
DB_PORT=5432
DB_USER=postgres
DB_PASSWORD=<your-local-db-password>
DB_NAME=insightsphere

# Anthropic API (已有)
ANTHROPIC_API_KEY=sk-ant-...
```

**生成安全的 JWT_SECRET**:

```bash
# 方法1: 使用 openssl
openssl rand -base64 32

# 方法2: 使用 Node.js
node -e "console.log(require('crypto').randomBytes(32).toString('base64'))"

# 复制输出结果，替换 JWT_SECRET 的值
```

### 3.2 验证后端运行

```bash
# 检查后端是否在运行
curl http://localhost:3000/health

# 应该返回:
# {"status":"ok","timestamp":"2025-10-18T..."}
```

**如果后端没有运行**:

```bash
cd /Users/yululiu/Documents/InsightSphere/backend
npm run dev
```

### 3.3 测试认证端点 (可选，使用 Mock 数据)

由于我们还没有真实的 Apple identity token，可以先测试 JWT 生成:

```bash
# 方法1: 使用 Node.js REPL 测试
cd /Users/yululiu/Documents/InsightSphere/backend
node

# 在 Node.js REPL 中:
const jwt = require('jsonwebtoken');
require('dotenv').config();
const secret = process.env.JWT_SECRET;
if (!secret) throw new Error('JWT_SECRET is required');
const token = jwt.sign({ userId: 'test-user-123', userType: 'registered' }, secret, { expiresIn: '30d' });
console.log('Token generated');

# 验证 token
const decoded = jwt.verify(token, secret);
console.log('Decoded:', decoded);

# 退出 REPL
.exit
```

---

## 第四步：iOS 应用测试

### 4.1 选择测试设备

**选项1: 真机测试 (推荐)**

1. 用数据线连接你的 iPhone/iPad
2. 在 Xcode 顶部工具栏，选择你的设备
3. 确保设备已登录 Apple ID (设置 → 你的名字)

**选项2: 模拟器测试**

1. Xcode 顶部工具栏选择模拟器，例如 "iPhone 15 Pro"
2. 在模拟器中登录 Apple ID:
   - 打开 "设置" app
   - 点击顶部 "登录 iPhone"
   - 输入你的 Apple ID 和密码

**注意**: 模拟器的 Apple Sign-In 可能不如真机稳定

### 4.2 构建和运行

1. 在 Xcode 中按 `Cmd + R` 或点击 "Run" 按钮
2. 等待编译完成 (首次编译可能需要 1-2 分钟)

**如果编译失败，常见错误**:

**错误1: "No signing certificate"**
```
解决方法:
1. Xcode → Preferences → Accounts
2. 点击 "+" 添加你的 Apple ID
3. 选择你的账号 → "Download Manual Profiles"
4. 返回项目 Signing & Capabilities，重新选择 Team
```

**错误2: "Bundle identifier is already in use"**
```
解决方法:
1. 修改 Bundle ID 为唯一值，例如: com.yourname.insightsphere
2. 同时修改 backend/.env 中的 APPLE_CLIENT_ID
3. 在 Apple Developer 网站注册这个新的 Bundle ID
```

**错误3: 找不到 AuthenticationServices 模块**
```
解决方法:
1. 检查 Deployment Target 是否 >= iOS 13.0
2. Target → General → Deployment Info → iOS 13.0 或更高
```

### 4.3 完整登录流程测试

**测试步骤**:

1. **启动应用**
   - 应该看到 LoginView (浅蓝色背景)
   - 显示 InsightSphere logo 和 "Sign in with Apple" 按钮

2. **点击 "Sign in with Apple"**
   - 会弹出 Apple 授权页面
   - 显示: "InsightSphere wants to use 'apple.com' to sign in"

3. **首次登录选项**
   - **Share My Email**: 选择 "Share My Email" 或 "Hide My Email"
   - **Name**: 可以编辑你的姓名
   - 点击 "Continue"

4. **Face ID / Touch ID 验证**
   - 真机: 使用 Face ID 或 Touch ID
   - 模拟器: 点击确认

5. **观察后端日志**

打开新终端窗口，查看后端输出:
```bash
cd /Users/yululiu/Documents/InsightSphere/backend
# 后端日志应该显示:

POST /api/auth/apple
✅ Apple token verified: { sub: '001234.abc...', email: 'user@example.com' }
Executed query: SELECT * FROM users WHERE apple_id = $1
✅ New user created: <uuid>
✅ JWT token generated
```

6. **验证成功登录**
   - 应该看到 LoginView 消失
   - 自动切换到 MainTabView (Home 页面)
   - 底部显示 4 个 tab: Home | History | Vault | Settings

7. **检查 Settings 页面**
   - 点击底部 "Settings" tab
   - 应该显示你的 email (可能是 privaterelay 地址)
   - 显示 "已登录"
   - 底部有红色 "退出登录" 按钮

### 4.4 Session 持久化测试

1. **Force quit 应用**
   - 真机: 上滑关闭应用
   - 模拟器: Cmd + Shift + H 回到主屏幕，向上滑动应用卡片

2. **重新启动应用**
   - 应该 **直接进入 MainTabView**，不需要重新登录

3. **检查后端日志**
   ```
   (不应该有新的 POST /api/auth/apple 请求)
   ```

4. **检查 Xcode Console 日志**
   - View → Debug Area → Show Debug Area (Cmd + Shift + Y)
   - 应该看到:
   ```
   ✅ User session restored: <uuid>
   ```

### 4.5 API 调用测试

1. **在 Home 页面粘贴 YouTube URL**
   ```
   https://www.youtube.com/watch?v=dQw4w9WgXcQ
   ```

2. **点击 "Generate Insight" 按钮**

3. **检查后端日志**
   ```
   POST /api/insights/generate
   Headers: {
     'Authorization': 'Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...'
   }
   ✅ User authenticated: <uuid>
   🚀 Processing video URL: https://www.youtube.com/watch?v=...
   ```

4. **验证 JWT Token 被正确发送**
   - 后端应该识别出 Bearer token
   - 不应该看到 "Unauthorized" 错误

### 4.6 退出登录测试

1. **点击 Settings tab**
2. **滚动到底部，点击 "退出登录"**
3. **确认退出**
   - 弹出确认框: "您确定要退出登录吗？"
   - 点击 "确认退出"

4. **验证退出成功**
   - 应该自动切换到 LoginView
   - Settings 页面应该显示 "未登录"

5. **检查 Xcode Console**
   ```
   ✅ Token deleted from Keychain
   ✅ User logged out
   ```

6. **验证 Token 已删除**
   - 重启应用
   - 应该显示 LoginView (不会自动登录)

---

## 第五步：常见问题排查

### 问题1: "Sign in with Apple" 按钮点击无反应

**可能原因**:
- Capability 没有正确添加
- Bundle ID 不匹配

**解决方法**:
```bash
# 1. 检查 Xcode Signing & Capabilities
# 确保看到 "Sign in with Apple" capability

# 2. 检查 Bundle ID
# Project → General → Identity → Bundle Identifier
# 必须与 Apple Developer 网站注册的一致

# 3. Clean Build Folder
# Xcode → Product → Clean Build Folder (Cmd + Shift + K)
# 然后重新运行 (Cmd + R)
```

### 问题2: Apple 授权页面显示 "Invalid Client"

**可能原因**:
- `APPLE_CLIENT_ID` 配置错误
- App ID 没有启用 Sign in with Apple

**解决方法**:
```bash
# 1. 检查 backend/.env
cat backend/.env | grep APPLE_CLIENT_ID
# 应该显示: APPLE_CLIENT_ID=com.insightsphere.app

# 2. 确保与 Xcode Bundle ID 一致
# Xcode → Target → General → Bundle Identifier

# 3. 在 Apple Developer 网站验证
# https://developer.apple.com/account/resources/identifiers/list
# 找到你的 App ID，确保 "Sign in with Apple" 已启用
```

### 问题3: 后端返回 "Invalid Apple Sign-In token"

**可能原因**:
- 网络问题导致无法连接 Apple 验证服务
- Token 已过期

**解决方法**:
```bash
# 1. 检查后端日志详细错误
cd backend
npm run dev

# 查找错误信息:
# ❌ Apple token verification failed: <error details>

# 2. 验证网络连接
curl https://appleid.apple.com/.well-known/openid-configuration
# 应该返回 JSON 配置

# 3. 检查 apple-signin-auth 版本
npm list apple-signin-auth
# 如果版本过旧，更新:
npm update apple-signin-auth
```

### 问题4: JWT Token 解析失败

**可能原因**:
- `JWT_SECRET` 不一致
- Token 格式错误

**解决方法**:
```bash
# 1. 验证 JWT_SECRET 设置
cd backend
node -r dotenv/config -e "console.log(process.env.JWT_SECRET ? 'SET' : 'NOT SET')"

# 2. 测试 JWT 生成和验证
node
> const jwt = require('jsonwebtoken');
> require('dotenv').config();
> const secret = process.env.JWT_SECRET;
> if (!secret) throw new Error('JWT_SECRET is required');
> const token = jwt.sign({ userId: 'test' }, secret);
> jwt.verify(token, secret);
# 应该返回: { userId: 'test', iat: ..., exp: ... }
> .exit

# 3. 检查 iOS 发送的 Token 格式
# 在 backend/src/middleware/auth.ts 添加日志:
console.log('Authorization header:', req.header('Authorization'));

# 应该显示: Authorization header: Bearer eyJhbGc...
```

### 问题5: Keychain 存储失败 (iOS)

**可能原因**:
- 模拟器 Keychain 权限问题
- App 重新安装导致 Keychain 数据丢失

**解决方法**:
```swift
// 在 UserManager.swift 的 saveToken() 方法添加详细日志:

private func saveToken(_ token: String) {
    let data = Data(token.utf8)
    let query: [String: Any] = [
        kSecClass as String: kSecClassGenericPassword,
        kSecAttrService as String: keychainService,
        kSecAttrAccount as String: tokenKey,
        kSecValueData as String: data
    ]

    SecItemDelete(query as CFDictionary)
    let status = SecItemAdd(query as CFDictionary, nil)

    // 添加详细日志
    print("🔐 Keychain save status: \(status)")
    if status != errSecSuccess {
        print("❌ Keychain error code: \(status)")
        print("   Error description: \(SecCopyErrorMessageString(status, nil) ?? "Unknown" as CFString)")
    }
}
```

**常见错误码**:
- `-25300`: Item already exists (正常，会被删除后重新添加)
- `-34018`: Keychain access denied (需要重置模拟器)

**重置模拟器 Keychain**:
```bash
# 完全重置模拟器
xcrun simctl erase all

# 或者只重置特定模拟器
xcrun simctl list  # 找到设备 UDID
xcrun simctl erase <UDID>
```

---

## 第六步：生产环境部署准备

### 6.1 安全配置检查清单

- [ ] **JWT_SECRET 已更改**
  ```bash
  # 不要使用默认值！
  openssl rand -base64 32
  # 将结果设置到生产环境变量
  ```

- [ ] **使用 HTTPS**
  ```swift
  // iOS InsightService.swift
  private let baseURL = "https://api.insightsphere.com"  // 不是 http://
  ```

- [ ] **Bundle ID 已注册**
  - Apple Developer 网站已创建 App ID
  - 已启用 Sign in with Apple capability
  - Provisioning Profile 已下载

- [ ] **移除测试代码**
  ```typescript
  // 删除 backend/src/index.ts 中的调试端点 (如果有):
  // app.post('/api/auth/debug/generate-token', ...)
  ```

- [ ] **环境变量验证**
  ```bash
  # 生产环境必须设置:
  JWT_SECRET=<strong-random-string>
  APPLE_CLIENT_ID=com.insightsphere.app
  NODE_ENV=production
  ```

### 6.2 部署后端到 Railway / Vercel

**Railway 部署** (推荐用于 Node.js):

```bash
# 1. 安装 Railway CLI
npm install -g @railway/cli

# 2. 登录
railway login

# 3. 初始化项目
cd /Users/yululiu/Documents/InsightSphere/backend
railway init

# 4. 设置环境变量
railway variables set JWT_SECRET=<your-secret>
railway variables set APPLE_CLIENT_ID=com.insightsphere.app
railway variables set DB_HOST=<railway-postgres-host>
railway variables set DB_PORT=5432
railway variables set DB_USER=postgres
railway variables set DB_PASSWORD=<railway-db-password>
railway variables set DB_NAME=railway

# 5. 部署
railway up

# 6. 获取 API URL
railway status
# 复制 URL，例如: https://insightsphere-backend.up.railway.app
```

**更新 iOS baseURL**:
```swift
// XCode/InsightSphere/InsightSphere/Services/InsightService.swift
private let baseURL = "https://insightsphere-backend.up.railway.app/api"
```

### 6.3 TestFlight 提交

1. **Archive 应用**
   ```
   Xcode → Product → Archive
   等待构建完成 (2-5 分钟)
   ```

2. **上传到 App Store Connect**
   ```
   Window → Organizer → Archives
   选择最新的 archive
   点击 "Distribute App"
   选择 "App Store Connect"
   点击 "Upload"
   ```

3. **配置 TestFlight**
   ```
   访问 https://appstoreconnect.apple.com
   选择 InsightSphere
   点击 "TestFlight" tab
   添加测试用户
   发送邀请邮件
   ```

---

## 测试检查清单

### ✅ 本地开发环境

- [ ] Apple Developer 账号已注册
- [ ] App ID 已创建并启用 Sign in with Apple
- [ ] Xcode 项目已添加 Sign in with Apple capability
- [ ] backend/.env 中 APPLE_CLIENT_ID 已配置
- [ ] JWT_SECRET 已设置为强密码
- [ ] 后端服务运行正常 (http://localhost:3000/health)

### ✅ iOS 应用测试

- [ ] 应用启动显示 LoginView
- [ ] 点击 "Sign in with Apple" 弹出授权页面
- [ ] 首次登录可以选择 Share/Hide Email
- [ ] Face ID / Touch ID 验证通过
- [ ] 登录成功后自动切换到 MainTabView
- [ ] Settings 页面显示用户 email
- [ ] 重启应用后自动恢复登录状态 (不需要重新登录)
- [ ] API 调用包含 Authorization: Bearer <token> header
- [ ] 退出登录后切换回 LoginView
- [ ] 退出后重启应用显示 LoginView (不会自动登录)

### ✅ 后端验证

- [ ] POST /api/auth/apple 返回 200 和 JWT token
- [ ] JWT token 可以正确解析 (包含 userId 和 userType)
- [ ] 数据库中创建了新用户记录 (user_type = 'registered')
- [ ] API 请求正确识别 Bearer token
- [ ] 无效 token 返回 401 Unauthorized

### ✅ 安全检查

- [ ] JWT_SECRET 不是默认值
- [ ] Token 存储在 iOS Keychain (不是 UserDefaults)
- [ ] 生产环境使用 HTTPS (不是 HTTP)
- [ ] Apple Client ID 与 Bundle ID 匹配

---

## 快速测试脚本

保存以下脚本用于快速测试：

```bash
#!/bin/bash
# test_auth.sh - 认证系统快速测试

echo "🧪 InsightSphere 认证系统测试"
echo "================================"

# 1. 检查后端是否运行
echo "1️⃣ 检查后端服务..."
if curl -s http://localhost:3000/health > /dev/null; then
    echo "   ✅ 后端运行正常"
else
    echo "   ❌ 后端未运行，请先启动: cd backend && npm run dev"
    exit 1
fi

# 2. 检查数据库连接
echo "2️⃣ 检查数据库连接..."
psql -h localhost -U postgres -d insightsphere -c "SELECT COUNT(*) FROM users;" > /dev/null 2>&1
if [ $? -eq 0 ]; then
    echo "   ✅ 数据库连接正常"
else
    echo "   ❌ 数据库连接失败"
    exit 1
fi

# 3. 检查环境变量
echo "3️⃣ 检查环境变量..."
cd backend
if grep -q "APPLE_CLIENT_ID=com.insightsphere.app" .env; then
    echo "   ✅ APPLE_CLIENT_ID 已配置"
else
    echo "   ⚠️  APPLE_CLIENT_ID 未配置或不正确"
fi

if grep -q "JWT_SECRET=" .env && ! grep -q "JWT_SECRET=insightsphere-secret-key-change-in-production" .env; then
    echo "   ✅ JWT_SECRET 已自定义"
else
    echo "   ⚠️  JWT_SECRET 未配置或使用不安全的旧默认值"
fi

# 4. 检查认证端点
echo "4️⃣ 检查认证端点..."
AUTH_ENDPOINT=$(curl -s -o /dev/null -w "%{http_code}" -X POST http://localhost:3000/api/auth/apple \
  -H "Content-Type: application/json" \
  -d '{}')

if [ "$AUTH_ENDPOINT" = "401" ] || [ "$AUTH_ENDPOINT" = "400" ]; then
    echo "   ✅ 认证端点响应正常 (期望 400/401，因为没有有效 token)"
else
    echo "   ❌ 认证端点异常: HTTP $AUTH_ENDPOINT"
fi

echo ""
echo "✅ 基础测试完成！现在可以在 iOS 应用中测试 Apple Sign-In"
echo ""
echo "📱 下一步:"
echo "   1. 在 Xcode 中运行应用 (Cmd+R)"
echo "   2. 点击 'Sign in with Apple'"
echo "   3. 完成授权流程"
echo "   4. 检查后端日志确认认证成功"
```

使用方法:
```bash
chmod +x test_auth.sh
./test_auth.sh
```

---

## 总结

完成以上所有步骤后，你将拥有一个完整的、安全的用户认证系统：

1. ✅ 用户可以通过 Apple Sign-In 登录
2. ✅ JWT Token 安全存储在 iOS Keychain
3. ✅ 会话在应用重启后自动恢复
4. ✅ 所有 API 请求包含认证令牌
5. ✅ 用户可以随时退出登录

**预计总时间**: 30-45 分钟
**难度**: 中等 (需要 Apple Developer 账号)

如果遇到任何问题，参考 "常见问题排查" 部分，或查看详细日志进行调试。

祝测试顺利！🚀
