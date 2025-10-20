# Google Cloud Console 导航指南

## 🎯 如何找到 OAuth 配置页面

---

## 步骤 1: 访问 Google Cloud Console

1. 打开浏览器，访问：https://console.cloud.google.com/
2. 使用你的 Google 账号登录

---

## 步骤 2: 创建或选择项目

### 如果你还没有项目：

1. 页面顶部导航栏，点击 **项目下拉菜单**（通常显示 "Select a project" 或 "选择项目"）
   - 位置：左上角，Google Cloud 图标右侧
   - 图标：📁 或者显示当前项目名称

2. 在弹出的对话框中，点击右上角的 **"NEW PROJECT"**（新建项目）按钮

3. 填写项目信息：
   - **Project name**（项目名称）：输入 `InsightSphere`
   - **Organization**（组织）：留空（No organization）
   - **Location**（位置）：留空

4. 点击 **"CREATE"**（创建）按钮

5. 等待项目创建（约 10-30 秒）

6. 创建成功后，确保顶部导航栏显示的是你刚创建的项目 "InsightSphere"

---

## 步骤 3: 找到 API 和服务菜单

### 方法 A: 使用左侧导航菜单（推荐）

1. 在页面左上角，点击 **☰ 汉堡菜单图标**（三条横线）
   - 如果菜单已经展开，可以跳过这一步

2. 在左侧菜单中，向下滚动找到 **"APIs & Services"**（API 和服务）
   - 英文界面：**APIs & Services**
   - 中文界面：**API 和服务**
   - 图标：🔌 或类似图标

3. 点击 **"APIs & Services"**，会展开子菜单

### 方法 B: 使用搜索框（更快）

1. 在页面顶部的搜索框中输入：`OAuth consent screen`
2. 在搜索结果中点击 **"OAuth consent screen"**

### 方法 C: 使用直接链接

直接访问：https://console.cloud.google.com/apis/credentials/consent

⚠️ **注意**：使用直接链接前，确保你已经选择了正确的项目（顶部导航栏显示 "InsightSphere"）

---

## 步骤 4: 导航到 OAuth 同意屏幕

在 **"APIs & Services"** 子菜单中，你会看到以下选项：

```
APIs & Services
├── Dashboard（信息中心）
├── Library（库）
├── Credentials（凭据）★ 这里创建客户端 ID
├── OAuth consent screen（OAuth 同意屏幕）★ 先配置这个
├── Domain verification（域名验证）
└── ...
```

### 配置顺序：

**第一步：配置 OAuth 同意屏幕**
1. 点击 **"OAuth consent screen"**（OAuth 同意屏幕）
   - 位置：在 "Credentials" 上面或下面

**第二步：创建凭据**
2. 点击 **"Credentials"**（凭据）
   - 在这里创建 iOS 和 Web 客户端 ID

---

## 步骤 5: 配置 OAuth 同意屏幕（详细步骤）

### 5.1 选择用户类型

1. 进入 **OAuth consent screen** 页面后，你会看到两个选项：

   ```
   ○ Internal（内部）
      仅供组织内部用户使用

   ● External（外部）← 选择这个
      任何 Google 账号都可以使用
   ```

2. 选择 **"External"**（外部）

3. 点击 **"CREATE"**（创建）按钮

### 5.2 填写应用信息（第 1 页）

你会看到一个表单，包含以下字段：

#### **App information（应用信息）**

| 字段 | 说明 | 填写内容 |
|------|------|----------|
| **App name** ⚠️ 必填 | 应用名称 | `InsightSphere` |
| **User support email** ⚠️ 必填 | 用户支持邮箱 | 选择你的 Gmail 地址 |
| **App logo** | 应用图标 | 留空（可选） |

#### **App domain（应用域名）**（可选，暂时留空）

| 字段 | 填写内容 |
|------|----------|
| Application home page | 留空 |
| Application privacy policy link | 留空 |
| Application terms of service link | 留空 |

#### **Authorized domains（授权域）**（可选，暂时留空）

这个字段暂时留空。

#### **Developer contact information（开发者联系信息）** ⚠️ 必填

| 字段 | 填写内容 |
|------|----------|
| Email addresses | 输入你的邮箱地址 |

#### 完成第 1 页

填写完成后，点击页面底部的 **"SAVE AND CONTINUE"**（保存并继续）

### 5.3 配置作用域（第 2 页 - Scopes）

1. 这个页面显示应用请求的权限范围
2. 默认情况下，已经包含基本的用户信息权限（email, profile, openid）
3. 对于登录功能，默认权限已经足够
4. 直接点击 **"SAVE AND CONTINUE"**（保存并继续）

### 5.4 添加测试用户（第 3 页 - Test users）

⚠️ **重要**：在应用未发布前，只有测试用户可以登录！

1. 点击 **"+ ADD USERS"**（添加用户）按钮

2. 在弹出的对话框中，输入你的 Gmail 地址（可以添加多个，每行一个）：
   ```
   your-email@gmail.com
   ```

3. 点击 **"ADD"**（添加）

4. 确认测试用户已添加到列表中

5. 点击 **"SAVE AND CONTINUE"**（保存并继续）

### 5.5 摘要（第 4 页 - Summary）

1. 检查你的配置信息
2. 确认无误后，点击 **"BACK TO DASHBOARD"**（返回信息中心）

✅ **OAuth 同意屏幕配置完成！**

---

## 步骤 6: 创建 OAuth 客户端 ID

### 6.1 导航到凭据页面

1. 在左侧菜单，点击 **"Credentials"**（凭据）
   - 位置：在 "OAuth consent screen" 上面或下面

2. 或者直接访问：https://console.cloud.google.com/apis/credentials

### 6.2 创建第一个客户端 ID（iOS）

1. 在 **Credentials** 页面顶部，点击 **"+ CREATE CREDENTIALS"**（创建凭据）

2. 在下拉菜单中，选择 **"OAuth client ID"**（OAuth 客户端 ID）

3. 如果这是你第一次创建客户端 ID，可能会提示你先配置 OAuth 同意屏幕
   - 如果已经完成步骤 5，可以忽略这个提示

4. 填写 iOS 客户端信息：

   | 字段 | 说明 | 填写内容 |
   |------|------|----------|
   | **Application type** ⚠️ 必选 | 应用类型 | 选择 **"iOS"** |
   | **Name** ⚠️ 必填 | 客户端名称 | `InsightSphere iOS` |
   | **Bundle ID** ⚠️ 必填 | iOS Bundle 标识符 | `com.lulu.insightsphere` |

   ⚠️ **Bundle ID 必须与 Xcode 项目中的完全一致！**

5. 点击 **"CREATE"**（创建）

6. 创建成功后，会弹出一个对话框，显示：
   ```
   OAuth client created

   Your Client ID
   123456789-abcdefghij.apps.googleusercontent.com

   Your iOS URL scheme
   com.googleusercontent.apps.123456789-abcdefghij
   ```

7. **重要**：复制并保存 **Client ID**（客户端 ID）
   ```
   iOS 客户端 ID: _____________________________________________
   ```

8. 点击 **"OK"** 关闭对话框

### 6.3 创建第二个客户端 ID（Web）

9. 再次点击顶部的 **"+ CREATE CREDENTIALS"** → **"OAuth client ID"**

10. 填写 Web 客户端信息：

    | 字段 | 说明 | 填写内容 |
    |------|------|----------|
    | **Application type** ⚠️ 必选 | 应用类型 | 选择 **"Web application"** |
    | **Name** ⚠️ 必填 | 客户端名称 | `InsightSphere Backend` |
    | **Authorized JavaScript origins** | JS 源 | 留空 |
    | **Authorized redirect URIs** | 重定向 URI | 留空 |

11. 点击 **"CREATE"**（创建）

12. 创建成功后，会弹出对话框显示：
    ```
    OAuth client created

    Your Client ID
    987654321-xyz.apps.googleusercontent.com

    Your Client Secret
    GOCSPX-...（不需要）
    ```

13. **重要**：复制并保存 **Client ID**（只需要 ID，不需要 Secret）
    ```
    Web 客户端 ID: _____________________________________________
    ```

14. 点击 **"OK"** 关闭对话框

---

## 步骤 7: 验证配置

### 7.1 查看已创建的凭据

1. 在 **Credentials** 页面，你应该看到 **"OAuth 2.0 Client IDs"** 部分

2. 应该有两个客户端 ID：

   | Name | Type | Client ID |
   |------|------|-----------|
   | InsightSphere iOS | iOS | 123456...apps.googleusercontent.com |
   | InsightSphere Backend | Web application | 987654...apps.googleusercontent.com |

### 7.2 检查 OAuth 同意屏幕状态

1. 点击左侧菜单的 **"OAuth consent screen"**

2. 确认：
   - ✅ Publishing status: Testing（测试中）
   - ✅ User type: External（外部）
   - ✅ Test users: 包含你的邮箱

---

## 🎯 完成标志

当你完成所有步骤后，你应该拥有：

✅ **Google Cloud 项目**：InsightSphere
✅ **OAuth 同意屏幕**：已配置（外部，测试模式）
✅ **测试用户**：已添加你的 Gmail
✅ **iOS 客户端 ID**：已创建并保存
✅ **Web 客户端 ID**：已创建并保存

### 保存的信息：

```
项目名称: InsightSphere
iOS 客户端 ID: _______________________________________________
Web 客户端 ID: _______________________________________________
```

---

## 📸 关键页面位置总结

### 左侧导航菜单路径：

```
☰ 汉堡菜单
└── APIs & Services（API 和服务）
    ├── OAuth consent screen（OAuth 同意屏幕）← 第一步：配置这个
    └── Credentials（凭据）                    ← 第二步：创建客户端 ID
```

### 快速链接（确保已选择项目）：

- **OAuth 同意屏幕**：https://console.cloud.google.com/apis/credentials/consent
- **凭据**：https://console.cloud.google.com/apis/credentials

---

## 🆘 找不到菜单？

### 问题 1: 找不到 "APIs & Services"

**解决方法**：
1. 点击左上角的 **☰ 汉堡菜单图标**（三条横线）
2. 向下滚动菜单
3. 查找 "APIs & Services" 或 "API 和服务"

**备用方法**：
1. 使用顶部搜索框
2. 输入：`OAuth consent screen`
3. 点击搜索结果

### 问题 2: 提示 "无法访问此页面"

**原因**：可能没有选择正确的项目

**解决方法**：
1. 检查顶部导航栏的项目名称
2. 如果不是 "InsightSphere"，点击项目下拉菜单
3. 选择正确的项目

### 问题 3: 界面是中文的，找不到对应选项

**中英文对照**：

| 英文 | 中文 |
|------|------|
| APIs & Services | API 和服务 |
| OAuth consent screen | OAuth 同意屏幕 |
| Credentials | 凭据 |
| CREATE CREDENTIALS | 创建凭据 |
| OAuth client ID | OAuth 客户端 ID |
| External | 外部 |
| Internal | 内部 |
| Test users | 测试用户 |

---

## 下一步

当你成功获得两个客户端 ID 后：

```bash
cd /Users/yululiu/Documents/InsightSphere

bash configure_google_signin.sh \
  "<你的iOS客户端ID>" \
  "<你的Web客户端ID>"
```

这个脚本会自动配置 Info.plist 和 backend/.env 文件。

---

**如果还是找不到，请告诉我你看到的页面内容，我会帮你找到正确的位置！**
