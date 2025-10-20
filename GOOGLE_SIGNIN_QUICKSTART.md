# Google Sign-In 快速配置指南

## ✅ 已完成的工作

### iOS 代码（已完成）
- ✅ UserManager.swift - 添加了 `handleGoogleSignIn()` 方法
- ✅ InsightSphereApp.swift - 添加了 `.onOpenURL` 处理
- ✅ LoginView.swift - 启用了 Google 登录按钮

### 后端（已完成）
- ✅ `/api/auth/google` 端点已实现
- ✅ Google ID Token 验证逻辑已就绪

---

## 📋 你需要完成的步骤

### 步骤 1: 在 Xcode 中安装 Google Sign-In SDK

1. 打开 Xcode 项目：`XCode/InsightSphere/InsightSphere.xcodeproj`
2. 点击项目导航器中的 **InsightSphere** 项目（蓝色图标）
3. 选择 **InsightSphere** target
4. 点击顶部的 **"Package Dependencies"** 标签
5. 点击左下角的 **"+"** 按钮
6. 在搜索框输入：
   ```
   https://github.com/google/GoogleSignIn-iOS
   ```
7. 点击 **"Add Package"**
8. **Dependency Rule**：选择 **"Up to Next Major Version"**，版本填 `7.0.0`
9. 点击 **"Add Package"**
10. 在弹出的窗口中，勾选：
    - ✅ **GoogleSignIn**
    - ✅ **GoogleSignInSwift**
11. 点击 **"Add Package"**

等待 Xcode 下载和安装包（可能需要几分钟）。

---

### 步骤 2: 配置 Google Cloud Console

#### 2.1 创建项目和 OAuth 客户端

1. 访问 [Google Cloud Console](https://console.cloud.google.com/)
2. 创建新项目或选择现有项目
3. 导航到：**API 和服务 → 凭据**
4. 点击 **"+ 创建凭据"** → **"OAuth 客户端 ID"**

#### 2.2 创建 iOS 客户端 ID

5. **应用类型**：选择 **"iOS"**
6. **名称**：填写 `InsightSphere iOS`
7. **Bundle ID**：填写 `com.lulu.insightsphere`
8. 点击 **"创建"**
9. **保存客户端 ID**，格式类似：
   ```
   123456789-abcdefghij.apps.googleusercontent.com
   ```

#### 2.3 创建 Web 客户端 ID（后端需要）

10. 再次点击 **"+ 创建凭据"** → **"OAuth 客户端 ID"**
11. **应用类型**：选择 **"Web 应用"**
12. **名称**：填写 `InsightSphere Backend`
13. 点击 **"创建"**
14. **保存这个客户端 ID**（后端会用到）

#### 2.4 配置 OAuth 同意屏幕（如果还没配置）

15. 导航到：**API 和服务 → OAuth 同意屏幕**
16. 选择 **"外部"** → 点击 **"创建"**
17. 填写：
    - **应用名称**：InsightSphere
    - **用户支持电子邮件**：你的邮箱
    - **开发者联系信息**：你的邮箱
18. 一路点击 **"保存并继续"**，直到完成

---

### 步骤 3: 配置后端环境变量

编辑 `backend/.env` 文件，添加或更新：

```bash
# Google OAuth Configuration
GOOGLE_CLIENT_ID=<你的 Web 客户端 ID>
```

**重要**：这里使用的是 **Web 客户端 ID**，不是 iOS 客户端 ID。

然后重启后端：

```bash
cd /Users/yululiu/Documents/InsightSphere/backend
# 如果后端正在运行，先停止（Ctrl+C）
npm run dev
```

---

### 步骤 4: 配置 iOS Info.plist

1. 在 Xcode 中，找到并打开：`InsightSphere/Info.plist`

2. 在文件底部添加以下配置（使用 Source Code 模式更简单）：

**方法 A：使用 Property List Editor（图形界面）**

点击 Info.plist，在列表底部点击 **"+"**，添加：

| Key | Type | Value |
|-----|------|-------|
| `GIDClientID` | String | `<你的 iOS 客户端 ID>` |
| `GIDServerClientID` | String | `<你的 Web 客户端 ID>` |
| `CFBundleURLTypes` | Array | （展开后添加） |

展开 `CFBundleURLTypes`，添加 Item 0（Dictionary），再展开添加：

| Key | Type | Value |
|-----|------|-------|
| `CFBundleTypeRole` | String | `Editor` |
| `CFBundleURLSchemes` | Array | （展开后添加） |

展开 `CFBundleURLSchemes`，添加 Item 0（String），值为：`com.googleusercontent.apps.YOUR_CLIENT_ID`

**方法 B：使用 Source Code 模式（更简单）**

1. 右键点击 Info.plist → **"Open As"** → **"Source Code"**
2. 在 `</dict>` 标签前添加：

```xml
<key>GIDClientID</key>
<string>YOUR_IOS_CLIENT_ID.apps.googleusercontent.com</string>

<key>GIDServerClientID</key>
<string>YOUR_WEB_CLIENT_ID.apps.googleusercontent.com</string>

<key>CFBundleURLTypes</key>
<array>
    <dict>
        <key>CFBundleTypeRole</key>
        <string>Editor</string>
        <key>CFBundleURLSchemes</key>
        <array>
            <string>com.googleusercontent.apps.YOUR_IOS_CLIENT_ID</string>
        </array>
    </dict>
</array>
```

**URL Scheme 格式说明**：

如果你的 iOS 客户端 ID 是：
```
123456789-abcdefghij.apps.googleusercontent.com
```

那么 URL Scheme 应该填写：
```
com.googleusercontent.apps.123456789-abcdefghij
```

**规则**：
1. 去掉 `.apps.googleusercontent.com` 后缀
2. 得到：`123456789-abcdefghij`
3. 前面加上：`com.googleusercontent.apps.`
4. 最终：`com.googleusercontent.apps.123456789-abcdefghij`

---

### 步骤 5: 编译和测试

1. 在 Xcode 中按 `Cmd + Shift + K` 清理构建
2. 按 `Cmd + R` 运行应用（模拟器或真机都可以）

#### 预期结果

1. 看到登录界面，有 3 个按钮：
   - **开发模式登录**（仅 DEBUG 模式）
   - **使用 Apple 账号登录**
   - **使用 Google 登录**（新启用）

2. 点击 **"使用 Google 登录"**：
   - 弹出 Google 登录界面（Safari 或 WebView）
   - 选择你的 Google 账号
   - 授权应用访问基本信息
   - 跳转回应用

3. 登录成功后：
   - 应用切换到主界面（MainTabView）
   - 进入 Settings 查看，应该显示你的 Gmail 地址

#### 验证后端

查看后端控制台日志，应该看到：

```
🔵 Google OAuth request received
✅ Google token verified for user: 123456789
   Email: your-email@gmail.com
✅ Created new user via Google OAuth: <UUID>
```

查询数据库验证用户已创建：

```bash
PGPASSWORD="Maomilaoshi123!!" psql -h localhost -U postgres -d insightsphere \
  -c "SELECT id, email, google_id, subscription_tier FROM users WHERE google_id IS NOT NULL;"
```

---

## 🔍 常见问题

### Q1: Xcode 提示 "No such module 'GoogleSignIn'"

**原因**：包没有正确安装

**解决**：
1. 确认 Package Dependencies 中有 GoogleSignIn-iOS
2. 按 `Cmd + Shift + K` 清理构建
3. 关闭 Xcode 重新打开
4. 重新编译

### Q2: 点击 Google 登录后没反应

**原因**：Info.plist 的 URL Scheme 配置不正确

**解决**：
1. 检查 `CFBundleURLSchemes` 中的值
2. 确保格式为：`com.googleusercontent.apps.YOUR_CLIENT_ID`
3. 确保 `GIDClientID` 填写的是 iOS 客户端 ID

### Q3: "Invalid Google OAuth token" 错误

**原因**：后端配置问题

**解决**：
1. 检查 `backend/.env` 的 `GOOGLE_CLIENT_ID`
2. 确保使用的是 **Web 客户端 ID**，不是 iOS 客户端 ID
3. 重启后端服务

### Q4: Google 登录界面显示 "该应用未通过验证"

**原因**：OAuth 同意屏幕未发布

**解决**：
1. Google Cloud Console → OAuth 同意屏幕
2. 点击 **"发布应用"**
3. 或者在开发阶段，添加你的 Gmail 为测试用户

---

## 📊 配置检查清单

使用这个清单确保所有步骤都完成：

### Xcode
- [ ] 安装了 GoogleSignIn SDK（Package Dependencies）
- [ ] 看到 GoogleSignIn 和 GoogleSignInSwift 两个包
- [ ] 编译成功，无 "No such module" 错误

### Google Cloud Console
- [ ] 创建了 iOS 客户端 ID（Bundle ID: com.lulu.insightsphere）
- [ ] 创建了 Web 客户端 ID
- [ ] 配置了 OAuth 同意屏幕
- [ ] 保存了两个客户端 ID

### 后端
- [ ] 更新了 `backend/.env`（`GOOGLE_CLIENT_ID`）
- [ ] 使用的是 **Web 客户端 ID**
- [ ] 重启了后端服务
- [ ] 后端日志显示 "Server running on port 3000"

### iOS Info.plist
- [ ] 添加了 `GIDClientID`（iOS 客户端 ID）
- [ ] 添加了 `GIDServerClientID`（Web 客户端 ID）
- [ ] 添加了 `CFBundleURLTypes` 和 `CFBundleURLSchemes`
- [ ] URL Scheme 格式正确（`com.googleusercontent.apps.XXX`）

### 测试
- [ ] 应用编译成功
- [ ] 看到 Google 登录按钮（不灰色）
- [ ] 点击后弹出 Google 登录界面
- [ ] 登录成功后跳转回应用
- [ ] Settings 页面显示 Gmail 地址
- [ ] 数据库中有新用户记录（`google_id` 不为空）

---

## 🎯 完成后

当所有步骤完成后，你将拥有：

✅ **3 种登录方式**：
1. Apple Sign-In（生产环境需要配置）
2. Google Sign-In（完整可用）
3. 开发模式登录（仅 DEBUG 模式）

✅ **用户数据存储**：
- PostgreSQL 数据库自动创建用户
- 区分 Apple 用户（`apple_id`）和 Google 用户（`google_id`）
- JWT token 安全存储在 Keychain

✅ **跨设备同步准备**：
- 用户数据存储在云端
- 同一个 Google 账号在不同设备登录会识别为同一用户

---

## 📖 完整文档

如需更详细的配置说明和故障排查，请查看：
[GOOGLE_SIGNIN_SETUP.md](GOOGLE_SIGNIN_SETUP.md)

---

**祝配置顺利！有问题随时告诉我。**
