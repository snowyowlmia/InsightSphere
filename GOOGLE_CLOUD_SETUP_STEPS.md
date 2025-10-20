# Google Cloud Console 配置详细步骤

## 步骤 2️⃣: 配置 Google Cloud Console

### 前提条件
- 你需要有一个 Google 账号
- 访问 [Google Cloud Console](https://console.cloud.google.com/)

---

## 第一部分：创建项目

### 1. 创建新项目

1. 访问：https://console.cloud.google.com/
2. 登录你的 Google 账号
3. 点击顶部导航栏左侧的项目下拉菜单（默认显示 "Select a project"）
4. 在弹出的对话框中，点击右上角的 **"NEW PROJECT"**
5. 填写项目信息：
   - **Project name**（项目名称）：`InsightSphere`
   - **Organization**（组织）：留空（No organization）
   - **Location**（位置）：留空（No organization）
6. 点击 **"CREATE"**
7. 等待项目创建完成（约 10-30 秒）
8. 创建成功后，确保顶部导航栏显示的是 "InsightSphere" 项目

---

## 第二部分：配置 OAuth 同意屏幕

### 2. 配置 OAuth 同意屏幕

1. 在左侧菜单中，找到并点击：**APIs & Services**（API 和服务）
2. 点击 **OAuth consent screen**（OAuth 同意屏幕）
3. 选择 **User Type**：
   - 选择 **"External"**（外部）
   - 这允许任何 Google 账号登录你的应用
4. 点击 **"CREATE"**

### 3. 填写应用信息（第 1 页 - App information）

5. **App name**（应用名称）：`InsightSphere`
6. **User support email**（用户支持电子邮件）：选择你的 Gmail 地址
7. **App logo**（应用徽标）：可选，暂时留空
8. **App domain**（应用域名）：可选，暂时留空
   - Application home page: 留空
   - Application privacy policy link: 留空
   - Application terms of service link: 留空
9. **Authorized domains**（授权域）：留空
10. **Developer contact information**（开发者联系信息）：
    - 填写你的邮箱地址
11. 点击 **"SAVE AND CONTINUE"**

### 4. 配置作用域（第 2 页 - Scopes）

12. 默认作用域已经足够（基本的用户信息）
13. 直接点击 **"SAVE AND CONTINUE"**

### 5. 测试用户（第 3 页 - Test users）

14. 点击 **"+ ADD USERS"**
15. 输入你的 Gmail 地址（用于测试）
16. 点击 **"ADD"**
17. 点击 **"SAVE AND CONTINUE"**

### 6. 摘要（第 4 页 - Summary）

18. 检查配置信息
19. 点击 **"BACK TO DASHBOARD"**

---

## 第三部分：创建 OAuth 客户端 ID

### 7. 创建 iOS 客户端 ID

1. 在左侧菜单，点击 **Credentials**（凭据）
2. 点击顶部的 **"+ CREATE CREDENTIALS"**
3. 选择 **"OAuth client ID"**
4. **Application type**（应用类型）：选择 **"iOS"**
5. 填写信息：
   - **Name**（名称）：`InsightSphere iOS`
   - **Bundle ID**：`com.lulu.insightsphere`
     - ⚠️ 这个必须与 Xcode 项目中的 Bundle Identifier 完全一致
6. 点击 **"CREATE"**
7. 在弹出的对话框中，你会看到：
   - **Client ID**：格式类似 `123456789-abcdefghij.apps.googleusercontent.com`
   - **iOS URL scheme**：格式类似 `com.googleusercontent.apps.123456789-abcdefghij`
8. **重要**：复制并保存 **Client ID**
   ```
   iOS 客户端 ID: _______________________________________________
   ```
9. 点击 **"OK"** 关闭对话框

### 8. 创建 Web 客户端 ID（后端需要）

10. 再次点击顶部的 **"+ CREATE CREDENTIALS"**
11. 选择 **"OAuth client ID"**
12. **Application type**（应用类型）：选择 **"Web application"**
13. 填写信息：
    - **Name**（名称）：`InsightSphere Backend`
    - **Authorized JavaScript origins**（授权的 JavaScript 源）：留空
    - **Authorized redirect URIs**（授权的重定向 URI）：留空
14. 点击 **"CREATE"**
15. 在弹出的对话框中，你会看到：
    - **Your Client ID**：格式类似 `123456789-xyz.apps.googleusercontent.com`
    - **Your Client Secret**：一串随机字符
16. **重要**：复制并保存 **Client ID**（不需要 Client Secret）
    ```
    Web 客户端 ID: _______________________________________________
    ```
17. 点击 **"OK"** 关闭对话框

---

## 第四部分：验证配置

### 9. 确认凭据已创建

1. 在 **Credentials** 页面，你应该看到两个 OAuth 2.0 客户端 ID：
   - `InsightSphere iOS` (iOS)
   - `InsightSphere Backend` (Web application)

2. 确保你已经保存了两个客户端 ID：
   ```
   iOS 客户端 ID: _______________.apps.googleusercontent.com
   Web 客户端 ID: _______________.apps.googleusercontent.com
   ```

---

## 完成标志

✅ 项目 "InsightSphere" 已创建
✅ OAuth 同意屏幕已配置（外部）
✅ iOS 客户端 ID 已创建（Bundle ID: com.lulu.insightsphere）
✅ Web 客户端 ID 已创建
✅ 两个客户端 ID 已保存

---

## 下一步

完成以上配置后，你将获得两个关键的客户端 ID：

1. **iOS 客户端 ID**：用于 iOS 应用的 Info.plist 配置
2. **Web 客户端 ID**：用于后端的环境变量配置

准备好后，继续执行步骤 3️⃣ 配置 Info.plist。

---

## 常见问题

### Q: 为什么需要两个客户端 ID？

**iOS 客户端 ID**：
- 用于 iOS 应用启动 Google 登录流程
- 配置在 Info.plist 中
- Google SDK 会使用它来生成登录界面

**Web 客户端 ID**：
- 用于后端验证 ID Token 的真实性
- 配置在后端 `.env` 文件中
- 防止伪造的 Token 被接受

这是 Google OAuth 2.0 的标准安全架构。

### Q: Bundle ID 一定要是 com.lulu.insightsphere 吗？

是的，必须与 Xcode 项目中的 Bundle Identifier 完全一致。

你可以在 Xcode 中查看当前的 Bundle ID：
1. 打开 Xcode 项目
2. 选择 InsightSphere target
3. 点击 "Signing & Capabilities" 标签
4. 查看 "Bundle Identifier" 字段

### Q: 如果我之前创建过项目怎么办？

可以复用现有项目，只需：
1. 选择现有项目（而不是创建新项目）
2. 跳过 "OAuth 同意屏幕" 配置（如果已配置）
3. 直接创建两个 OAuth 客户端 ID

### Q: 测试阶段会有限制吗？

是的，在 OAuth 同意屏幕未发布（Publish）时：
- 只有添加为"测试用户"的 Google 账号可以登录
- 最多 100 个测试用户
- 登录时会显示 "此应用未经验证" 的警告

发布应用后（需要 Google 审核）：
- 任何 Google 账号都可以登录
- 无测试用户限制
- 无警告提示

对于 MVP 测试阶段，暂时不需要发布应用。

---

**配置完成后，请告诉我你获得的两个客户端 ID，我会帮你完成后续配置。**
