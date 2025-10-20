# 匿名用户支持 - 实现进度

**日期**: 2025-10-18
**状态**: Backend 完成 ✅ | iOS 待实现 ⏳

---

## ✅ 已完成：Backend 匿名用户支持

### 1. 数据库改造

**执行的 SQL 变更**:
```sql
-- 添加用户类型字段
ALTER TABLE users
ADD COLUMN user_type VARCHAR(20) DEFAULT 'registered'
CHECK (user_type IN ('anonymous', 'registered'));

-- 添加设备ID字段（用于匿名用户识别）
ALTER TABLE users
ADD COLUMN device_id TEXT UNIQUE;

-- 创建索引加速查询
CREATE INDEX idx_users_device_id ON users(device_id);
CREATE INDEX idx_users_user_type ON users(user_type);

-- 将现有用户标记为正式用户
UPDATE users SET user_type = 'registered' WHERE user_type IS NULL;
```

**结果**:
- ✅ users 表现在支持两种用户类型
- ✅ 现有用户已安全迁移为 'registered'
- ✅ device_id 唯一约束防止重复注册

---

### 2. 新增 API 端点

#### `POST /api/auth/anonymous`

**功能**: 创建或获取匿名用户

**请求**:
```json
{
  "device_id": "XXXXXXXX-XXXX-XXXX-XXXX-XXXXXXXXXXXX"
}
```

**响应（新用户）**:
```json
{
  "success": true,
  "user": {
    "id": "5c1a91f5-bbb5-4669-a508-bd9c219be7ea",
    "userType": "anonymous",
    "deviceId": "TEST-DEVICE-12345-ABCDE",
    "subscriptionTier": "free"
  },
  "cached": false,
  "message": "Anonymous user created successfully"
}
```

**响应（已存在）**:
```json
{
  "success": true,
  "user": {
    "id": "5c1a91f5-bbb5-4669-a508-bd9c219be7ea",
    "userType": "anonymous",
    "deviceId": "TEST-DEVICE-12345-ABCDE",
    "subscriptionTier": "free"
  },
  "cached": true,
  "message": "Existing anonymous user found"
}
```

**特点**:
- ✅ 自动去重（同一设备ID只创建一次）
- ✅ 立即返回已存在用户
- ✅ 无需任何用户输入即可使用

---

### 3. 测试结果

```bash
# 第一次调用 - 创建新用户
$ curl -X POST http://localhost:3000/api/auth/anonymous \
  -H "Content-Type: application/json" \
  -d '{"device_id":"TEST-DEVICE-12345-ABCDE"}'

{
  "success": true,
  "user": {"id": "5c1a91f5-...", "userType": "anonymous", ...},
  "cached": false  # ← 新创建
}

# 第二次调用 - 返回已存在用户
$ curl -X POST http://localhost:3000/api/auth/anonymous \
  -H "Content-Type: application/json" \
  -d '{"device_id":"TEST-DEVICE-12345-ABCDE"}'

{
  "success": true,
  "user": {"id": "5c1a91f5-...", "userType": "anonymous", ...},
  "cached": true  # ← 使用缓存
}
```

✅ **验证通过！Backend 完全正常工作。**

---

## ⏳ 待实现：iOS 端

### Step 3: 创建 DeviceManager (下一步)

**文件**: `XCode/InsightSphere/InsightSphere/Utils/DeviceManager.swift`

**功能**: 生成并存储设备唯一 ID

```swift
import UIKit

class DeviceManager {
    static let shared = DeviceManager()

    private let deviceIdKey = "com.insightsphere.deviceId"

    /// 获取或生成设备唯一 ID
    var deviceId: String {
        // 1. 检查是否已有保存的 ID
        if let existing = UserDefaults.standard.string(forKey: deviceIdKey) {
            return existing
        }

        // 2. 使用 iOS 设备的 identifierForVendor (App 卸载后会重置)
        // 或生成新的 UUID 永久保存
        let newId = UIDevice.current.identifierForVendor?.uuidString ?? UUID().uuidString

        // 3. 保存到 UserDefaults
        UserDefaults.standard.set(newId, forKey: deviceIdKey)

        print("📱 Generated new device ID: \(newId)")
        return newId
    }
}
```

**说明**:
- `identifierForVendor`: iOS 提供的设备唯一标识符
  - ✅ 对同一厂商的 App 相同
  - ⚠️  App 卸载后会重置
  - ⚠️  同一设备不同厂商 App 不同
- 备选方案: 生成 UUID 并永久保存（推荐用于生产环境）

---

### Step 4: 创建 AuthService

**文件**: `XCode/InsightSphere/InsightSphere/Services/AuthService.swift`

**功能**: 自动注册匿名用户

```swift
import Foundation

class AuthService {
    static let shared = AuthService()

    private let baseURL = "http://localhost:3000"
    private let userIdKey = "com.insightsphere.userId"

    /// 当前用户 ID（可能为空）
    var currentUserId: String? {
        get { UserDefaults.standard.string(forKey: userIdKey) }
        set { UserDefaults.standard.set(newValue, forKey: userIdKey) }
    }

    /// 确保用户已注册（匿名或正式）
    func ensureUser() async throws -> String {
        // 1. 检查是否已有用户 ID
        if let userId = currentUserId {
            print("✅ Found existing user ID: \(userId)")
            return userId
        }

        // 2. 获取设备 ID
        let deviceId = DeviceManager.shared.deviceId

        // 3. 调用 Backend 注册匿名用户
        let url = URL(string: "\(baseURL)/api/auth/anonymous")!
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")

        let body = ["device_id": deviceId]
        request.httpBody = try JSONEncoder().encode(body)

        // 4. 发送请求
        let (data, _) = try await URLSession.shared.data(for: request)
        let response = try JSONDecoder().decode(AnonymousUserResponse.self, from: data)

        // 5. 保存用户 ID
        currentUserId = response.user.id

        print("✅ Registered anonymous user: \(response.user.id)")
        print("   - Device ID: \(deviceId)")
        print("   - Cached: \(response.cached)")

        return response.user.id
    }
}

// Response 模型
struct AnonymousUserResponse: Codable {
    let success: Bool
    let user: AnonymousUser
    let cached: Bool
    let message: String
}

struct AnonymousUser: Codable {
    let id: String
    let userType: String
    let deviceId: String
    let subscriptionTier: String
}
```

---

### Step 5: 集成到 App 启动流程

**修改文件**: `XCode/InsightSphere/InsightSphere/InsightSphereApp.swift`

```swift
import SwiftUI

@main
struct InsightSphereApp: App {
    init() {
        // App 启动时自动注册匿名用户
        Task {
            do {
                let userId = try await AuthService.shared.ensureUser()
                print("🚀 App ready with user: \(userId)")
            } catch {
                print("❌ Failed to ensure user: \(error)")
            }
        }
    }

    var body: some Scene {
        WindowGroup {
            MainTabView()
        }
    }
}
```

---

### Step 6: 更新 InsightService 使用用户 ID

**修改文件**: `XCode/InsightSphere/InsightSphere/Services/InsightService.swift`

```swift
// 添加到所有 API 请求的 header
private func addAuthHeader(to request: inout URLRequest) {
    if let userId = AuthService.shared.currentUserId {
        request.setValue(userId, forHTTPHeaderField: "X-User-Id")
    }
}

// 示例：调用历史记录 API
func addToHistory(insightId: String) async throws {
    let url = URL(string: "\(baseURL)/api/users/history/\(insightId)")!
    var request = URLRequest(url: url)
    request.httpMethod = "POST"

    // 添加用户 ID
    addAuthHeader(to: &request)

    let (_, response) = try await URLSession.shared.data(for: request)
    // 处理响应...
}
```

---

## 🎯 用户体验流程

### 当前实现（匿名用户）

```
1. 用户首次打开 App
   ↓
2. App.init() 调用 AuthService.ensureUser()
   ↓
3. AuthService 生成/获取设备 ID
   ↓
4. 调用 POST /api/auth/anonymous { device_id }
   ↓
5. Backend 创建匿名用户或返回已存在用户
   ↓
6. AuthService 保存用户 ID 到 UserDefaults
   ↓
7. 用户可以立即使用 App（无需登录）✅
   ↓
8. 所有 API 请求自动附带 X-User-Id header
   ↓
9. 历史记录和收藏自动关联到此匿名用户
```

### 未来扩展（登录后）

```
1. 用户点击 "Sign in with Apple"
   ↓
2. 获取 Apple identityToken
   ↓
3. 调用 POST /api/auth/apple {
     identityToken,
     device_id  ← 传递设备 ID 用于数据迁移
   }
   ↓
4. Backend:
   - 验证 Apple Token
   - 创建正式用户
   - 迁移匿名用户的历史记录和收藏
   - 删除匿名用户
   - 返回 JWT Token
   ↓
5. AuthService 保存 JWT Token（替换 X-User-Id）
   ↓
6. 用户在任何设备登录都能看到所有数据 ✅
```

---

## 📊 进度总结

### ✅ 已完成

| 任务 | 状态 | 文件 |
|------|------|------|
| 数据库 Schema 更新 | ✅ | migrations/005_add_anonymous_user_support.sql |
| Backend 匿名用户 API | ✅ | src/index.ts (POST /api/auth/anonymous) |
| API 测试验证 | ✅ | 通过 curl 测试 |
| Git 提交 | ✅ | Commit f187641 |

### ⏳ 待完成

| 任务 | 优先级 | 预计时间 |
|------|--------|----------|
| iOS DeviceManager | 🔴 高 | 15分钟 |
| iOS AuthService | 🔴 高 | 30分钟 |
| 集成到 App 启动 | 🔴 高 | 15分钟 |
| 更新 InsightService | 🟡 中 | 30分钟 |
| 端到端测试 | 🟡 中 | 30分钟 |

**总预计时间**: 2 小时

---

## 🚀 下一步行动

### 立即可以做的：

1. **创建 DeviceManager.swift**
   - 生成设备唯一 ID
   - 保存到 UserDefaults
   - 测试多次获取 ID 的一致性

2. **创建 AuthService.swift**
   - 实现 ensureUser() 方法
   - 调用 POST /api/auth/anonymous
   - 保存返回的用户 ID

3. **集成到 App 启动**
   - 修改 InsightSphereApp.swift
   - init() 中调用 ensureUser()
   - 测试首次启动和后续启动

4. **测试验证**
   - 首次打开 App → 创建匿名用户
   - 关闭重开 App → 使用已存在用户
   - 查看 Backend 日志确认匿名用户创建

---

**当前状态**: Backend 100% 完成 ✅ | iOS 0% 待开始 ⏳

**要继续吗？我可以现在开始创建 iOS DeviceManager 和 AuthService！**
