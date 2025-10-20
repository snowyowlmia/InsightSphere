# Google Sign-In 完整配置指南

## 📋 概述

本指南将帮助你在 InsightSphere iOS 应用中集成 Google 登录功能。

**后端状态**：✅ 已完成（`/api/auth/google` 端点已实现）
**iOS 状态**：⏳ 需要配置

---

## 步骤 1: 配置 Google Cloud Console

### 1.1 创建 Google Cloud 项目

1. 访问 [Google Cloud Console](https://console.cloud.google.com/)
2. 点击左上角的项目下拉菜单
3. 点击 **"新建项目"**
4. 输入项目名称：`InsightSphere`
5. 点击 **"创建"**

### 1.2 启用 Google Sign-In API

1. 在项目仪表板，点击 **"启用 API 和服务"**
2. 搜索 **"Google+ API"** 或 **"Google Sign-In API"**
3. 点击 **"启用"**

### 1.3 配置 OAuth 同意屏幕

1. 导航到：**API 和服务 → OAuth 同意屏幕**
2. 选择 **"外部"**（允许任何 Google 账号登录）
3. 填写应用信息：
   - **应用名称**：InsightSphere
   - **用户支持电子邮件**：你的邮箱
   - **开发者联系信息**：你的邮箱
4. 点击 **"保存并继续"**
5. 作用域：点击 **"保存并继续"**（默认即可）
6. 测试用户：可以添加你的 Gmail 账号（可选）
7. 点击 **"返回信息中心"**

### 1.4 创建 OAuth 2.0 客户端 ID

1. 导航到：**API 和服务 → 凭据**
2. 点击 **"+ 创建凭据"** → **"OAuth 客户端 ID"**

#### 创建 iOS 客户端 ID

3. **应用类型**：选择 **"iOS"**
4. **名称**：`InsightSphere iOS`
5. **Bundle ID**：输入 `com.lulu.insightsphere`
   - ⚠️ 必须与 Xcode 项目中的 Bundle Identifier 完全一致
6. 点击 **"创建"**
7. **保存客户端 ID**（格式类似：`123456789-abcdefg.apps.googleusercontent.com`）

#### 创建 Web 客户端 ID（后端验证需要）

8. 再次点击 **"+ 创建凭据"** → **"OAuth 客户端 ID"**
9. **应用类型**：选择 **"Web 应用"**
10. **名称**：`InsightSphere Backend`
11. 点击 **"创建"**
12. **保存客户端 ID**（后端会用这个）

### 1.5 下载配置文件（可选）

1. 在凭据页面，找到刚创建的 iOS 客户端
2. 点击下载图标，保存 `GoogleService-Info.plist`
   - 这个文件包含 `CLIENT_ID` 和其他配置

---

## 步骤 2: 配置后端环境变量

### 2.1 更新 `.env` 文件

```bash
# Google OAuth Configuration
GOOGLE_CLIENT_ID=<你的 Web 客户端 ID>
```

**示例**：
```bash
GOOGLE_CLIENT_ID=123456789-abcdefghijklmn.apps.googleusercontent.com
```

⚠️ **重要**：后端使用 **Web 客户端 ID**，不是 iOS 客户端 ID

### 2.2 重启后端服务

```bash
cd /Users/yululiu/Documents/InsightSphere/backend
npm run dev
```

---

## 步骤 3: 安装 Google Sign-In SDK（iOS）

### 3.1 在 Xcode 中添加 Swift Package

1. 打开 Xcode 项目：`XCode/InsightSphere/InsightSphere.xcodeproj`
2. 点击项目导航器中的 **InsightSphere** 项目（蓝色图标）
3. 选择 **InsightSphere** target
4. 点击顶部的 **"Package Dependencies"** 标签
5. 点击 **"+"** 按钮

### 3.2 添加 Google Sign-In 包

6. 在搜索框输入：
   ```
   https://github.com/google/GoogleSignIn-iOS
   ```
7. 点击 **"Add Package"**
8. **Dependency Rule**：选择 **"Up to Next Major Version"**，版本 `7.0.0`
9. 点击 **"Add Package"**
10. 选择 **"GoogleSignIn"** 和 **"GoogleSignInSwift"**
11. 点击 **"Add Package"**

---

## 步骤 4: 配置 Info.plist

### 4.1 找到 Info.plist 文件

路径：`XCode/InsightSphere/InsightSphere/Info.plist`

### 4.2 添加 URL Scheme

1. 在 Xcode 中打开 `Info.plist`
2. 右键点击空白区域 → **"Add Row"**
3. 添加以下配置：

**方式 1：XML 编辑**（Source Code 模式）

```xml
<key>CFBundleURLTypes</key>
<array>
    <dict>
        <key>CFBundleTypeRole</key>
        <string>Editor</string>
        <key>CFBundleURLSchemes</key>
        <array>
            <!-- 这里填写你的 iOS 客户端 ID 的反转格式 -->
            <!-- 如果你的客户端 ID 是: 123456-abc.apps.googleusercontent.com -->
            <!-- 那么这里填写: com.googleusercontent.apps.123456-abc -->
            <string>com.googleusercontent.apps.YOUR_CLIENT_ID_REVERSED</string>
        </array>
    </dict>
</array>

<key>GIDClientID</key>
<string>YOUR_IOS_CLIENT_ID.apps.googleusercontent.com</string>

<key>GIDServerClientID</key>
<string>YOUR_WEB_CLIENT_ID.apps.googleusercontent.com</string>
```

**方式 2：Property List 编辑器**（更简单）

1. 点击 Info.plist 文件
2. 在列表底部点击 **"+"** 添加新行
3. 添加以下键值对：

| Key | Type | Value |
|-----|------|-------|
| `GIDClientID` | String | `<你的 iOS 客户端 ID>` |
| `GIDServerClientID` | String | `<你的 Web 客户端 ID>` |
| `CFBundleURLTypes` | Array | （展开后添加下面内容） |

4. 展开 `CFBundleURLTypes`，点击 **"+"** 添加 Item 0（Dictionary）
5. 展开 Item 0，添加：

| Key | Type | Value |
|-----|------|-------|
| `CFBundleTypeRole` | String | `Editor` |
| `CFBundleURLSchemes` | Array | （展开后添加） |

6. 展开 `CFBundleURLSchemes`，点击 **"+"** 添加 Item 0（String）
7. Item 0 的值：你的反转客户端 ID
   - 例如：如果客户端 ID 是 `123456-abc.apps.googleusercontent.com`
   - 填写：`com.googleusercontent.apps.123456-abc`

### 4.3 URL Scheme 格式说明

**客户端 ID 示例**：
```
123456789-abcdefghij.apps.googleusercontent.com
```

**反转后的 URL Scheme**：
```
com.googleusercontent.apps.123456789-abcdefghij
```

**规则**：
1. 去掉 `.apps.googleusercontent.com` 后缀
2. 加上 `com.googleusercontent.apps.` 前缀
3. 拼接剩余部分

---

## 步骤 5: 更新 iOS 代码

### 5.1 更新 InsightSphereApp.swift

添加 Google Sign-In 的 URL 处理：

```swift
import SwiftUI
import GoogleSignIn

@main
struct InsightSphereApp: App {
    @StateObject private var userManager = UserManager.shared

    var body: some Scene {
        WindowGroup {
            if userManager.isAuthenticated {
                MainTabView()
            } else {
                LoginView()
            }
        }
        // 添加 Google Sign-In URL 处理
        .onOpenURL { url in
            GIDSignIn.sharedInstance.handle(url)
        }
    }
}
```

### 5.2 更新 UserManager.swift

添加 Google 登录处理函数：

```swift
import GoogleSignIn
import UIKit

// 在 UserManager 类中添加以下方法：

/// Google Sign-In 处理
func handleGoogleSignIn() async throws -> AuthResponse {
    // 1. 获取根视图控制器
    guard let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
          let rootViewController = windowScene.windows.first?.rootViewController else {
        throw NSError(domain: "UserManager", code: 4,
                     userInfo: [NSLocalizedDescriptionKey: "无法获取视图控制器"])
    }

    // 2. 触发 Google 登录流程
    let result = try await GIDSignIn.sharedInstance.signIn(
        withPresenting: rootViewController
    )

    // 3. 获取 ID Token
    guard let idToken = result.user.idToken?.tokenString else {
        throw NSError(domain: "UserManager", code: 5,
                     userInfo: [NSLocalizedDescriptionKey: "无法获取 Google ID Token"])
    }

    print("✅ Google 登录成功，ID Token: \(idToken.prefix(20))...")

    // 4. 发送到后端验证
    let requestBody: [String: Any] = [
        "idToken": idToken
    ]

    let response = try await sendAuthRequest(endpoint: "/auth/google", body: requestBody)

    // 5. 保存认证状态
    handleAuthSuccess(response: response)

    return response
}
```

### 5.3 更新 LoginView.swift

添加 Google 登录按钮：

```swift
import SwiftUI
import GoogleSignIn
import GoogleSignInSwift

struct LoginView: View {
    @StateObject private var userManager = UserManager.shared
    @State private var isLoading = false
    @State private var errorMessage: String?
    @State private var showError = false

    var body: some View {
        ZStack {
            // 背景色
            AppColors.backgroundLight
                .ignoresSafeArea()

            VStack(spacing: 30) {
                // Logo 和标题
                VStack(spacing: 16) {
                    Image(systemName: "lightbulb.fill")
                        .font(.system(size: 80))
                        .foregroundColor(AppColors.primary)

                    Text("InsightSphere")
                        .font(.system(size: 32, weight: .bold))
                        .foregroundColor(AppColors.textPrimary)

                    Text("将长视频转化为结构化洞察")
                        .font(.system(size: 16))
                        .foregroundColor(AppColors.textSecondary)
                }
                .padding(.bottom, 40)

                // 登录按钮区域
                VStack(spacing: 16) {
                    // Apple Sign In
                    SignInWithAppleButton(.signIn,
                        onRequest: { request in
                            request.requestedScopes = [.fullName, .email]
                        },
                        onCompletion: { result in
                            handleSignInResult(result)
                        }
                    )
                    .frame(height: 50)
                    .cornerRadius(8)

                    // Google Sign In
                    Button(action: {
                        Task {
                            await handleGoogleSignIn()
                        }
                    }) {
                        HStack {
                            Image(systemName: "globe")
                                .font(.system(size: 18))
                            Text("使用 Google 账号登录")
                                .font(.system(size: 16, weight: .semibold))
                        }
                        .frame(maxWidth: .infinity)
                        .frame(height: 50)
                        .background(Color.white)
                        .foregroundColor(.black)
                        .cornerRadius(8)
                        .overlay(
                            RoundedRectangle(cornerRadius: 8)
                                .stroke(Color.gray.opacity(0.3), lineWidth: 1)
                        )
                    }
                    .disabled(isLoading)

                    #if DEBUG
                    // 开发模式登录
                    Button(action: {
                        Task {
                            await handleDevModeLogin()
                        }
                    }) {
                        HStack {
                            Image(systemName: "hammer.fill")
                                .font(.system(size: 18))
                            Text("开发模式登录")
                                .font(.system(size: 16, weight: .semibold))
                        }
                        .frame(maxWidth: .infinity)
                        .frame(height: 50)
                        .background(AppColors.primary.opacity(0.1))
                        .foregroundColor(AppColors.primary)
                        .cornerRadius(8)
                        .overlay(
                            RoundedRectangle(cornerRadius: 8)
                                .stroke(AppColors.primary, lineWidth: 1)
                        )
                    }
                    .disabled(isLoading)
                    #endif
                }
                .padding(.horizontal, 40)

                // 加载指示器
                if isLoading {
                    ProgressView("登录中...")
                        .padding()
                }

                Spacer()
            }
            .padding(.top, 100)
        }
        .alert("登录失败", isPresented: $showError) {
            Button("确定", role: .cancel) {}
        } message: {
            Text(errorMessage ?? "未知错误")
        }
    }

    // Apple Sign-In 处理
    private func handleSignInResult(_ result: Result<ASAuthorization, Error>) {
        switch result {
        case .success(let authorization):
            isLoading = true
            Task {
                do {
                    _ = try await userManager.handleAppleSignIn(authorization: authorization)
                    isLoading = false
                } catch {
                    isLoading = false
                    errorMessage = error.localizedDescription
                    showError = true
                }
            }
        case .failure(let error):
            errorMessage = error.localizedDescription
            showError = true
        }
    }

    // Google Sign-In 处理
    private func handleGoogleSignIn() async {
        isLoading = true
        do {
            _ = try await userManager.handleGoogleSignIn()
            isLoading = false
        } catch {
            isLoading = false
            errorMessage = error.localizedDescription
            showError = true
        }
    }

    // 开发模式登录
    private func handleDevModeLogin() async {
        isLoading = true

        // 模拟网络延迟
        try? await Task.sleep(nanoseconds: 500_000_000)

        let mockResponse = AuthResponse(
            success: true,
            user: AuthUser(
                id: "dev-user-123",
                email: "dev-user@test.com",
                subscriptionTier: "free"
            ),
            token: "dev-mock-token-\(UUID().uuidString)",
            isNewUser: false,
            message: "开发模式登录成功"
        )

        userManager.handleAuthSuccess(response: mockResponse)
        isLoading = false
    }
}
```

---

## 步骤 6: 测试 Google 登录

### 6.1 编译并运行

1. 在 Xcode 中按 `Cmd + Shift + K` 清理构建
2. 按 `Cmd + R` 运行应用（可以在模拟器或真机）

### 6.2 测试流程

1. 应用启动后，应该看到 3 个登录按钮：
   - **使用 Apple 账号登录**
   - **使用 Google 账号登录**（新增）
   - **开发模式登录**（仅 DEBUG 模式）

2. 点击 **"使用 Google 账号登录"**

3. 应该弹出 Google 登录界面：
   - 如果是第一次，会跳转到 Safari/WebView
   - 选择你的 Google 账号
   - 授权应用访问基本信息

4. 登录成功后：
   - 应用跳转到主界面（MainTabView）
   - Settings 页面显示你的 Gmail 地址
   - 后端数据库创建新用户记录

### 6.3 验证后端

检查后端日志：

```bash
# 应该看到类似输出：
🔵 Google OAuth request received
✅ Google token verified for user: 123456789
   Email: your-email@gmail.com
✅ Created new user via Google OAuth: <UUID>
```

查询数据库：

```bash
PGPASSWORD="Maomilaoshi123!!" psql -h localhost -U postgres -d insightsphere \
  -c "SELECT id, email, google_id, subscription_tier FROM users WHERE google_id IS NOT NULL;"
```

---

## 🔍 常见问题排查

### Q1: "无法获取 Google ID Token"

**原因**：Google Sign-In SDK 配置不正确

**解决**：
1. 检查 `Info.plist` 中的 `GIDClientID` 是否正确
2. 确认使用的是 **iOS 客户端 ID**，不是 Web 客户端 ID
3. 重新编译应用

### Q2: "Invalid Google OAuth token"

**原因**：后端验证失败

**解决**：
1. 检查后端 `.env` 文件的 `GOOGLE_CLIENT_ID`
2. 确认使用的是 **Web 客户端 ID**，不是 iOS 客户端 ID
3. 重启后端服务

### Q3: Google 登录界面不弹出

**原因**：URL Scheme 配置错误

**解决**：
1. 检查 `Info.plist` 中的 `CFBundleURLSchemes`
2. 确认格式为：`com.googleusercontent.apps.YOUR_CLIENT_ID`
3. 确保 Bundle ID 与 Google Console 中的一致

### Q4: 登录成功但没有跳转回应用

**原因**：`onOpenURL` 处理器未配置

**解决**：
检查 `InsightSphereApp.swift` 是否添加了：
```swift
.onOpenURL { url in
    GIDSignIn.sharedInstance.handle(url)
}
```

### Q5: "该应用未通过验证"警告

**原因**：OAuth 同意屏幕未发布

**解决**：
1. Google Cloud Console → OAuth 同意屏幕
2. 点击 **"发布应用"**
3. 或者在测试阶段，添加测试用户（你的 Gmail）

---

## 📊 完整配置检查清单

### Google Cloud Console
- [ ] 创建了 Google Cloud 项目
- [ ] 启用了 Google Sign-In API
- [ ] 配置了 OAuth 同意屏幕
- [ ] 创建了 iOS 客户端 ID
- [ ] 创建了 Web 客户端 ID
- [ ] 保存了两个客户端 ID

### 后端配置
- [ ] 更新了 `backend/.env` 文件（`GOOGLE_CLIENT_ID`）
- [ ] 使用的是 **Web 客户端 ID**
- [ ] 重启了后端服务
- [ ] `/api/auth/google` 端点可以访问

### iOS 配置
- [ ] 安装了 GoogleSignIn SDK（Swift Package）
- [ ] 更新了 `Info.plist`（`GIDClientID`、`GIDServerClientID`、`CFBundleURLSchemes`）
- [ ] 更新了 `InsightSphereApp.swift`（`onOpenURL`）
- [ ] 更新了 `UserManager.swift`（`handleGoogleSignIn`）
- [ ] 更新了 `LoginView.swift`（Google 登录按钮）
- [ ] Bundle ID 与 Google Console 中的一致

### 测试验证
- [ ] 应用编译成功
- [ ] 看到 Google 登录按钮
- [ ] 点击后弹出 Google 登录界面
- [ ] 登录成功后跳转回应用
- [ ] Settings 页面显示 Gmail 地址
- [ ] 后端数据库创建了用户记录

---

## 🎯 下一步

完成 Google 登录后，你将拥有：
- ✅ Apple Sign-In
- ✅ Google Sign-In
- ✅ 开发模式登录（仅 DEBUG）

**未来扩展**：
- 微信登录（需要微信开放平台账号）
- 手机号登录（需要短信服务）
- 邮箱/密码登录（传统方式）

---

**配置完成后，请测试并告诉我结果！**
