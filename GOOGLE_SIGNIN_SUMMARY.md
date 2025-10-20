# Google Sign-In 配置总结

## 🎯 目标

为 InsightSphere iOS 应用添加 Google 登录功能，让用户可以使用 Gmail 账号登录。

---

## ✅ 已完成的工作（我已经为你做好了）

### iOS 代码（100% 完成）

1. ✅ **UserManager.swift** - Google 登录处理逻辑
   - `handleGoogleSignIn()` 方法
   - ID Token 获取和验证
   - 认证状态管理

2. ✅ **InsightSphereApp.swift** - URL 回调处理
   - `.onOpenURL` 处理 Google 登录跳转

3. ✅ **LoginView.swift** - 登录界面
   - Google 登录按钮
   - 加载状态和错误处理

### 后端代码（100% 完成）

1. ✅ **authService.ts** - Google OAuth 验证
   - `verifyGoogleToken()` 方法
   - ID Token 验证逻辑

2. ✅ **index.ts** - API 端点
   - `POST /api/auth/google` 端点
   - 用户创建和登录逻辑
   - JWT Token 生成

3. ✅ **数据库支持**
   - `users` 表支持 `google_id` 字段
   - 自动创建和查找用户

---

## 📋 你需要完成的配置（3 个步骤）

### 步骤 1️⃣: 在 Xcode 中安装 Google Sign-In SDK

**时间**：2-3 分钟

**操作**：
1. 打开 Xcode 项目
2. Package Dependencies → 点击 "+" 按钮
3. 添加包：`https://github.com/google/GoogleSignIn-iOS`
4. 选择版本 `7.0.0`，勾选 GoogleSignIn 和 GoogleSignInSwift

**详细步骤**：查看 [GOOGLE_SIGNIN_TODO.md](GOOGLE_SIGNIN_TODO.md) 的步骤 1

---

### 步骤 2️⃣: 配置 Google Cloud Console

**时间**：5-10 分钟

**操作**：
1. 访问 [Google Cloud Console](https://console.cloud.google.com/)
2. 创建项目："InsightSphere"
3. 配置 OAuth 同意屏幕（外部）
4. 创建两个 OAuth 客户端 ID：
   - **iOS 客户端 ID**（Bundle ID: `com.lulu.insightsphere`）
   - **Web 客户端 ID**

**详细步骤**：查看 [GOOGLE_CLOUD_SETUP_STEPS.md](GOOGLE_CLOUD_SETUP_STEPS.md)

**输出**：两个客户端 ID
```
iOS 客户端 ID: xxxxxxx-xxx.apps.googleusercontent.com
Web 客户端 ID: xxxxxxx-xxx.apps.googleusercontent.com
```

---

### 步骤 3️⃣: 运行配置脚本

**时间**：1 分钟

**操作**：
使用你在步骤 2 获得的两个客户端 ID，运行：

```bash
cd /Users/yululiu/Documents/InsightSphere

bash configure_google_signin.sh \
  "<iOS客户端ID>" \
  "<Web客户端ID>"
```

**示例**：
```bash
bash configure_google_signin.sh \
  "123456789-abc.apps.googleusercontent.com" \
  "987654321-xyz.apps.googleusercontent.com"
```

**脚本会自动**：
- ✅ 更新 `backend/.env` 添加 `GOOGLE_CLIENT_ID`
- ✅ 更新 `Info.plist` 添加 Google 配置
- ✅ 生成正确的 URL Scheme
- ✅ 创建备份文件

---

## 🧪 测试流程

配置完成后：

1. **重启后端**（如果正在运行）：
   ```bash
   cd backend && npm run dev
   ```

2. **在 Xcode 编译并运行**：
   - `Cmd + Shift + K` 清理
   - `Cmd + R` 运行

3. **测试登录**：
   - 点击 "使用 Google 登录"
   - 选择 Google 账号
   - 授权应用
   - 自动跳转回应用

4. **验证成功**：
   - 进入 Settings 页面
   - 看到你的 Gmail 地址
   - 显示 "已登录" 状态

---

## 📂 相关文档

我为你创建了以下文档来帮助配置：

### 主要文档

1. **[GOOGLE_SIGNIN_TODO.md](GOOGLE_SIGNIN_TODO.md)** ⭐ 推荐先看这个
   - 完整的配置待办清单
   - 逐步操作指南
   - 配置检查清单

2. **[GOOGLE_CLOUD_SETUP_STEPS.md](GOOGLE_CLOUD_SETUP_STEPS.md)**
   - Google Cloud Console 详细配置步骤
   - 包含截图说明和常见问题

3. **[GOOGLE_SIGNIN_QUICKSTART.md](GOOGLE_SIGNIN_QUICKSTART.md)**
   - 快速开始指南
   - 简洁版配置流程

### 辅助工具

4. **[configure_google_signin.sh](configure_google_signin.sh)**
   - 自动化配置脚本
   - 一键配置 Info.plist 和 .env

---

## 🔍 配置架构图

```
┌─────────────────────────────────────────────────────────────┐
│                   Google Sign-In 架构                        │
└─────────────────────────────────────────────────────────────┘

┌──────────────┐         ┌──────────────┐         ┌──────────────┐
│              │         │              │         │              │
│  iOS 应用    │ ─────> │  Google      │ ─────> │  后端 API    │
│  (Swift)     │         │  OAuth 2.0   │         │  (Node.js)   │
│              │         │              │         │              │
└──────────────┘         └──────────────┘         └──────────────┘
      │                        │                        │
      │                        │                        │
      ▼                        ▼                        ▼
┌──────────────┐         ┌──────────────┐         ┌──────────────┐
│ Info.plist   │         │ Google Cloud │         │ .env         │
│              │         │ Console      │         │              │
│ ✓ GIDClient  │         │ ✓ iOS ID     │         │ ✓ GOOGLE_    │
│   ID         │         │ ✓ Web ID     │         │   CLIENT_ID  │
│ ✓ URL Scheme │         │ ✓ OAuth同意  │         │              │
└──────────────┘         └──────────────┘         └──────────────┘
```

---

## 🎯 配置流程

```
步骤 1: Xcode 安装 SDK
   ↓
步骤 2: Google Cloud Console 配置
   ↓
   获得两个客户端 ID
   ↓
步骤 3: 运行配置脚本
   ↓
   自动更新 Info.plist 和 .env
   ↓
测试：编译 → 运行 → 登录 → 验证
```

---

## 🔒 安全架构说明

### 为什么需要两个客户端 ID？

1. **iOS 客户端 ID**：
   - 用于 iOS 应用启动 Google 登录
   - 配置在 `Info.plist` 中
   - 公开的，打包在应用内

2. **Web 客户端 ID**：
   - 用于后端验证 ID Token 的真实性
   - 配置在后端 `.env` 中
   - 私密的，不暴露给客户端

### 认证流程

```
1. 用户点击 "使用 Google 登录"
   ↓
2. iOS 使用 iOS 客户端 ID 启动 Google OAuth
   ↓
3. 用户在 Google 页面登录并授权
   ↓
4. Google 返回 ID Token（包含用户信息）
   ↓
5. iOS 将 ID Token 发送到后端 /api/auth/google
   ↓
6. 后端使用 Web 客户端 ID 验证 ID Token
   ↓
7. 验证成功，后端创建/查找用户
   ↓
8. 后端生成 JWT Token（30 天有效期）
   ↓
9. iOS 保存 JWT Token 到 Keychain
   ↓
10. 应用切换到主界面
```

---

## 📊 配置完成后的功能

### 登录方式（共 3 种）

1. 🍎 **Apple Sign-In**
   - 需要 Apple Developer 账号
   - 使用 Apple ID 登录

2. 🌐 **Google Sign-In**（新增）
   - 使用 Gmail 账号登录
   - 无需额外付费

3. 🔧 **开发模式登录**
   - 仅 DEBUG 模式可见
   - 快速测试用

### 用户数据

- 存储在 PostgreSQL 数据库
- 支持多种登录方式（`apple_id`, `google_id`）
- JWT Token 安全存储在 Keychain
- 30 天自动登录

### 跨设备支持

- 同一个 Google 账号可以在多台设备登录
- 数据自动同步（基于用户 ID）
- 退出登录后数据保留在云端

---

## 🆘 需要帮助？

### 查看文档

```bash
# 打开主要配置指南
open /Users/yululiu/Documents/InsightSphere/GOOGLE_SIGNIN_TODO.md

# 打开 Google Cloud Console 步骤
open /Users/yululiu/Documents/InsightSphere/GOOGLE_CLOUD_SETUP_STEPS.md

# 打开快速开始指南
open /Users/yululiu/Documents/InsightSphere/GOOGLE_SIGNIN_QUICKSTART.md
```

### 查看配置状态

```bash
# 检查后端配置
grep GOOGLE_CLIENT_ID backend/.env

# 检查 Info.plist 配置
plutil -p XCode/InsightSphere/InsightSphere/Info.plist | grep GID
```

---

## ✅ 下一步

1. **现在开始**：打开 [GOOGLE_SIGNIN_TODO.md](GOOGLE_SIGNIN_TODO.md)
2. **按照步骤 1-3** 逐步完成配置
3. **遇到问题**：查看各个文档的 "常见问题" 部分
4. **配置完成**：运行测试验证功能正常

---

**祝配置顺利！有任何问题随时告诉我。** 🚀
