# Google Sign-In 配置待办事项

## 🎯 你需要完成的三个步骤

---

## ✅ 步骤 1: 在 Xcode 中安装 Google Sign-In SDK

### 操作步骤：

1. 打开 Xcode 项目：
   ```bash
   open /Users/yululiu/Documents/InsightSphere/XCode/InsightSphere/InsightSphere.xcodeproj
   ```

2. 在 Xcode 中：
   - 点击左侧项目导航器的 **InsightSphere** 项目（蓝色图标）
   - 选择 **InsightSphere** target
   - 点击顶部的 **"Package Dependencies"** 标签
   - 点击左下角的 **"+"** 按钮

3. 添加包：
   - 在搜索框输入：`https://github.com/google/GoogleSignIn-iOS`
   - 点击 **"Add Package"**
   - Dependency Rule 选择：**"Up to Next Major Version"**，版本 `7.0.0`
   - 再次点击 **"Add Package"**
   - 勾选：✅ GoogleSignIn 和 ✅ GoogleSignInSwift
   - 点击 **"Add Package"**

4. 等待下载完成（1-2 分钟）

### 完成标志：
在 "Package Dependencies" 列表中看到 `googlesignin-ios` 包

---

## ⏸️ 步骤 2: 配置 Google Cloud Console

### 操作步骤：

详细步骤请查看：
```bash
open /Users/yululiu/Documents/InsightSphere/GOOGLE_CLOUD_SETUP_STEPS.md
```

### 快速总结：

1. 访问 [Google Cloud Console](https://console.cloud.google.com/)
2. 创建项目：`InsightSphere`
3. 配置 OAuth 同意屏幕（选择"外部"）
4. 创建两个 OAuth 客户端 ID：
   - **iOS 客户端 ID**（Bundle ID: `com.lulu.insightsphere`）
   - **Web 客户端 ID**

### 需要保存的信息：

完成后，你会得到两个客户端 ID：

```
iOS 客户端 ID: _______________.apps.googleusercontent.com
Web 客户端 ID: _______________.apps.googleusercontent.com
```

### 完成标志：
拥有两个客户端 ID（以 `.apps.googleusercontent.com` 结尾）

---

## ⏸️ 步骤 3: 配置 Info.plist 和后端环境变量

### 方法 A: 使用自动化脚本（推荐）

当你完成步骤 2 后，运行以下命令：

```bash
cd /Users/yululiu/Documents/InsightSphere

bash configure_google_signin.sh \
  "<你的iOS客户端ID>" \
  "<你的Web客户端ID>"
```

**示例**：
```bash
bash configure_google_signin.sh \
  "123456789-abc.apps.googleusercontent.com" \
  "987654321-xyz.apps.googleusercontent.com"
```

这个脚本会自动：
- ✅ 更新 `backend/.env` 添加 `GOOGLE_CLIENT_ID`
- ✅ 更新 `Info.plist` 添加 Google 配置
- ✅ 自动生成正确的 URL Scheme
- ✅ 创建 Info.plist 备份

### 方法 B: 手动配置

如果脚本失败，可以手动配置：

#### 3.1 更新后端 `.env`

编辑 `backend/.env`，添加：

```bash
# Google OAuth Configuration
GOOGLE_CLIENT_ID=<你的Web客户端ID>
```

#### 3.2 更新 iOS `Info.plist`

编辑 `XCode/InsightSphere/InsightSphere/Info.plist`：

1. 右键点击 Info.plist → "Open As" → "Source Code"
2. 在 `</dict></plist>` 之前添加：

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

**URL Scheme 格式**：
- iOS 客户端 ID: `123456789-abc.apps.googleusercontent.com`
- URL Scheme: `com.googleusercontent.apps.123456789-abc`

### 完成标志：
- ✅ `backend/.env` 包含 `GOOGLE_CLIENT_ID`
- ✅ `Info.plist` 包含 `GIDClientID`、`GIDServerClientID` 和 `CFBundleURLSchemes`

---

## 🧪 步骤 4: 测试 Google 登录

### 4.1 重启后端（如果正在运行）

```bash
# 停止现有后端（Ctrl+C）
cd /Users/yululiu/Documents/InsightSphere/backend
npm run dev
```

### 4.2 编译并运行 iOS 应用

1. 在 Xcode 中按 `Cmd + Shift + K` 清理构建
2. 按 `Cmd + R` 运行应用

### 4.3 测试登录流程

1. 应用启动后，看到登录界面
2. 点击 **"使用 Google 登录"** 按钮
3. 应该跳转到 Google 登录页面（Safari/WebView）
4. 选择你的 Google 账号并授权
5. 自动跳转回 InsightSphere 应用
6. 应用切换到主界面（MainTabView）

### 4.4 验证登录成功

1. 在应用中，进入 **Settings** 页面
2. 应该显示你的 Gmail 地址
3. 应该显示 "已登录" 状态

### 4.5 检查后端日志

后端控制台应该显示：

```
🔵 Google OAuth request received
✅ Google token verified for user: 123456789
   Email: your-email@gmail.com
✅ Created new user via Google OAuth: <UUID>
```

### 4.6 验证数据库

```bash
PGPASSWORD="Maomilaoshi123!!" psql -h localhost -U postgres -d insightsphere \
  -c "SELECT id, email, google_id, subscription_tier FROM users WHERE google_id IS NOT NULL;"
```

应该看到新创建的用户记录。

---

## 📊 完整配置检查清单

使用这个清单确保所有步骤都完成：

### Xcode
- [ ] 安装了 GoogleSignIn SDK（Package Dependencies）
- [ ] 看到 GoogleSignIn 和 GoogleSignInSwift 两个包
- [ ] 编译成功，无 "No such module 'GoogleSignIn'" 错误

### Google Cloud Console
- [ ] 创建了 Google Cloud 项目："InsightSphere"
- [ ] 配置了 OAuth 同意屏幕（外部）
- [ ] 创建了 iOS 客户端 ID（Bundle ID: com.lulu.insightsphere）
- [ ] 创建了 Web 客户端 ID
- [ ] 保存了两个客户端 ID

### 后端配置
- [ ] `backend/.env` 包含 `GOOGLE_CLIENT_ID`
- [ ] 使用的是 **Web 客户端 ID**
- [ ] 重启了后端服务
- [ ] 后端日志显示 "Server running on port 3000"

### iOS 配置
- [ ] `Info.plist` 包含 `GIDClientID`（iOS 客户端 ID）
- [ ] `Info.plist` 包含 `GIDServerClientID`（Web 客户端 ID）
- [ ] `Info.plist` 包含 `CFBundleURLTypes` 和 `CFBundleURLSchemes`
- [ ] URL Scheme 格式正确（`com.googleusercontent.apps.XXX`）

### 测试验证
- [ ] 应用编译成功
- [ ] 看到 Google 登录按钮（不灰色）
- [ ] 点击后弹出 Google 登录界面
- [ ] 登录成功后跳转回应用
- [ ] Settings 页面显示 Gmail 地址
- [ ] 数据库中有新用户记录（`google_id` 不为空）

---

## 🔧 可用的帮助工具

### 查看配置状态

```bash
# 查看后端配置
grep GOOGLE_CLIENT_ID backend/.env

# 查看 Info.plist 配置
plutil -p XCode/InsightSphere/InsightSphere/Info.plist | grep -A 2 GID
```

### 如果配置出错

```bash
# 恢复 Info.plist 备份
cp XCode/InsightSphere/InsightSphere/Info.plist.backup XCode/InsightSphere/InsightSphere/Info.plist

# 重新运行配置脚本
bash configure_google_signin.sh <iOS_ID> <WEB_ID>
```

---

## 📚 参考文档

- **快速开始**：[GOOGLE_SIGNIN_QUICKSTART.md](GOOGLE_SIGNIN_QUICKSTART.md)
- **完整指南**：[GOOGLE_SIGNIN_SETUP.md](GOOGLE_SIGNIN_SETUP.md)
- **Cloud Console 详细步骤**：[GOOGLE_CLOUD_SETUP_STEPS.md](GOOGLE_CLOUD_SETUP_STEPS.md)

---

## 🆘 遇到问题？

### 常见错误和解决方案

1. **"No such module 'GoogleSignIn'"**
   - 解决：确认 Package Dependencies 中已添加 GoogleSignIn SDK
   - 清理构建：`Cmd + Shift + K`，然后重新编译

2. **点击 Google 登录后没反应**
   - 解决：检查 Info.plist 的 URL Scheme 配置
   - 确保格式为：`com.googleusercontent.apps.YOUR_CLIENT_ID`

3. **"Invalid Google OAuth token"**
   - 解决：检查后端 `.env` 的 `GOOGLE_CLIENT_ID`
   - 确保使用的是 **Web 客户端 ID**，不是 iOS 客户端 ID

4. **"该应用未通过验证"**
   - 解决：在 Google Cloud Console 添加你的 Gmail 为测试用户
   - 或者点击 "高级" → "继续前往 InsightSphere（不安全）"

---

## ✅ 完成标志

当你完成所有步骤后，你将拥有：

✅ **3 种登录方式**：
1. Apple Sign-In（需要 Apple Developer 账号）
2. Google Sign-In（完整可用）
3. 开发模式登录（仅 DEBUG 模式）

✅ **后端集成**：
- PostgreSQL 数据库自动创建用户
- JWT Token 认证
- 30 天有效期

✅ **iOS 应用**：
- Google Sign-In SDK 集成
- 完整的登录流程
- 安全的 Token 存储（Keychain）

---

**现在开始第 1 步：在 Xcode 中安装 Google Sign-In SDK！**

完成后告诉我，我会指导你进行下一步。
