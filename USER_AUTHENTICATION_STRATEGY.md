# User Authentication Strategy - Anonymous to Authenticated Migration

**Status**: 设计文档
**Date**: 2025-10-18
**Purpose**: 解决匿名用户到注册用户的平滑过渡问题

---

## 问题分析

### Current MVP Issue (X-User-Id Header)

```http
GET /api/users/history
X-User-Id: 55c245b0-a3a1-42ad-8b2d-cc9d7777cefd
```

**安全问题**:
- ❌ 用户可以伪造任何 UUID，查看他人数据
- ❌ 无法验证用户身份
- ❌ 无法防止恶意请求

### Future Authentication Requirements

1. **Apple Sign-In**: `identityToken` (JWT) → 验证后获取 Apple ID
2. **Google OAuth**: `idToken` (JWT) → 验证后获取 Google ID
3. **WeChat OAuth**: `code` → 换取 `openid`

**问题**: 用户在登录前已经生成了历史记录，如何迁移？

---

## 推荐方案：设备指纹 + JWT 双轨制

### Architecture Overview

```
Phase 1 (MVP): Device Fingerprint (匿名用户)
  └─ 生成设备唯一 ID → 存储历史记录到 device_id
  └─ 无需注册即可使用

Phase 2 (注册): 用户登录 → 数据迁移
  └─ 登录后自动合并 device_id 的历史到 user_id
  └─ 后续请求使用 JWT token

Phase 3 (跨设备): 已登录用户
  └─ 所有设备共享同一 user_id 的云端数据
```

---

## 数据库 Schema 调整

### 1. 修改 `users` 表 - 增加匿名用户支持

```sql
ALTER TABLE users ADD COLUMN user_type VARCHAR(20) DEFAULT 'registered';
-- user_type: 'anonymous' | 'registered'

ALTER TABLE users ADD COLUMN device_id TEXT UNIQUE;
-- device_id: iOS device UUID (for anonymous users)

-- 索引
CREATE INDEX idx_users_device_id ON users(device_id);
CREATE INDEX idx_users_user_type ON users(user_type);
```

### 2. 修改认证逻辑

```sql
-- Anonymous User Record (无需登录)
INSERT INTO users (user_type, device_id)
VALUES ('anonymous', 'DEVICE-UUID-HERE')
RETURNING id;

-- Registered User Record (登录后)
INSERT INTO users (user_type, email, apple_id)
VALUES ('registered', 'user@example.com', 'apple-id-123')
RETURNING id;
```

---

## iOS Client Implementation

### Step 1: Generate Device ID (首次启动)

```swift
// XCode/InsightSphere/InsightSphere/Utils/DeviceManager.swift

import UIKit

class DeviceManager {
    static let shared = DeviceManager()

    private let deviceIdKey = "com.insightsphere.deviceId"

    /// 获取或生成设备唯一 ID
    var deviceId: String {
        if let existing = UserDefaults.standard.string(forKey: deviceIdKey) {
            return existing
        }

        // 使用 iOS 设备的 identifierForVendor (卸载后会重置)
        // 或生成 UUID 永久保存在 Keychain (更安全)
        let newId = UIDevice.current.identifierForVendor?.uuidString ?? UUID().uuidString
        UserDefaults.standard.set(newId, forKey: deviceIdKey)
        return newId
    }
}
```

### Step 2: 匿名用户自动注册

```swift
// XCode/InsightSphere/InsightSphere/Services/AuthService.swift

class AuthService {
    static let shared = AuthService()

    /// 确保用户已注册（匿名或正式）
    func ensureUser() async throws -> User {
        // 1. 检查是否已有 JWT token (已登录用户)
        if let token = KeychainService.shared.getToken(),
           let user = try? await validateToken(token) {
            return user
        }

        // 2. 检查是否已有匿名用户
        if let userId = UserDefaults.standard.string(forKey: "anonymous_user_id") {
            return User(id: userId, userType: .anonymous)
        }

        // 3. 创建新的匿名用户
        let deviceId = DeviceManager.shared.deviceId
        let user = try await createAnonymousUser(deviceId: deviceId)

        // 保存匿名用户 ID
        UserDefaults.standard.set(user.id, forKey: "anonymous_user_id")

        return user
    }

    /// 创建匿名用户
    private func createAnonymousUser(deviceId: String) async throws -> User {
        let url = URL(string: "\(APIConfig.baseURL)/api/auth/anonymous")!
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")

        let body = ["device_id": deviceId]
        request.httpBody = try JSONEncoder().encode(body)

        let (data, _) = try await URLSession.shared.data(for: request)
        let response = try JSONDecoder().decode(AnonymousUserResponse.self, from: data)

        return response.user
    }
}
```

### Step 3: 用户登录 → 数据迁移

```swift
extension AuthService {
    /// Apple Sign-In 登录
    func signInWithApple(identityToken: String) async throws -> User {
        // 1. 获取当前匿名用户的 device_id (如果有)
        let deviceId = DeviceManager.shared.deviceId

        // 2. 调用后端登录接口
        let url = URL(string: "\(APIConfig.baseURL)/api/auth/apple")!
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")

        let body = [
            "identityToken": identityToken,
            "device_id": deviceId  // 传递设备 ID 用于数据迁移
        ]
        request.httpBody = try JSONEncoder().encode(body)

        let (data, _) = try await URLSession.shared.data(for: request)
        let response = try JSONDecoder().decode(AuthResponse.self, from: data)

        // 3. 保存 JWT token
        KeychainService.shared.saveToken(response.token)

        // 4. 清除匿名用户状态
        UserDefaults.standard.removeObject(forKey: "anonymous_user_id")

        // 5. 后端已自动迁移数据，返回正式用户
        return response.user
    }
}
```

---

## Backend API Implementation

### 1. 创建匿名用户

```typescript
// POST /api/auth/anonymous
app.post('/api/auth/anonymous', async (req, res) => {
  const { device_id } = req.body;

  if (!device_id) {
    return res.status(400).json({ error: 'Missing device_id' });
  }

  try {
    // 检查该设备是否已注册匿名用户
    const existing = await query(
      'SELECT * FROM users WHERE device_id = $1 AND user_type = $2',
      [device_id, 'anonymous']
    );

    if (existing.rows.length > 0) {
      return res.json({
        success: true,
        user: {
          id: existing.rows[0].id,
          userType: 'anonymous',
          deviceId: device_id,
        },
        message: 'Existing anonymous user found',
      });
    }

    // 创建新匿名用户
    const result = await query(
      `INSERT INTO users (user_type, device_id, subscription_tier)
       VALUES ('anonymous', $1, 'free')
       RETURNING id, user_type, device_id`,
      [device_id]
    );

    res.json({
      success: true,
      user: {
        id: result.rows[0].id,
        userType: 'anonymous',
        deviceId: device_id,
      },
      message: 'Anonymous user created',
    });
  } catch (error) {
    console.error('Failed to create anonymous user:', error);
    res.status(500).json({ error: 'Internal server error' });
  }
});
```

### 2. Apple Sign-In with Data Migration

```typescript
// POST /api/auth/apple
import jwt from 'jsonwebtoken';
import { AppleAuthProvider } from './providers/apple';

app.post('/api/auth/apple', async (req, res) => {
  const { identityToken, device_id } = req.body;

  try {
    // 1. 验证 Apple Identity Token
    const appleUser = await AppleAuthProvider.verify(identityToken);
    const appleId = appleUser.sub; // Apple's unique user ID

    // 2. 查找或创建正式用户
    let user = await query(
      'SELECT * FROM users WHERE apple_id = $1',
      [appleId]
    );

    let userId: string;
    let isNewUser = false;

    if (user.rows.length === 0) {
      // 新用户 - 创建正式账户
      const newUser = await query(
        `INSERT INTO users (user_type, apple_id, email, subscription_tier)
         VALUES ('registered', $1, $2, 'free')
         RETURNING id`,
        [appleId, appleUser.email || null]
      );
      userId = newUser.rows[0].id;
      isNewUser = true;

      console.log(`✅ Created new registered user: ${userId}`);
    } else {
      userId = user.rows[0].id;
      console.log(`✅ Existing user logged in: ${userId}`);
    }

    // 3. 数据迁移：如果提供了 device_id，迁移匿名用户的历史记录
    if (device_id) {
      await migrateAnonymousData(device_id, userId);
    }

    // 4. 生成 JWT token
    const token = jwt.sign(
      { userId, userType: 'registered' },
      process.env.JWT_SECRET!,
      { expiresIn: '30d' }
    );

    // 5. 返回用户信息和 token
    res.json({
      success: true,
      user: {
        id: userId,
        userType: 'registered',
        email: appleUser.email,
      },
      token,
      isNewUser,
      message: isNewUser ? 'Account created successfully' : 'Login successful',
    });
  } catch (error) {
    console.error('Apple Sign-In failed:', error);
    res.status(401).json({ error: 'Authentication failed' });
  }
});
```

### 3. 数据迁移逻辑

```typescript
// backend/src/services/dataMigrationService.ts

async function migrateAnonymousData(deviceId: string, targetUserId: string) {
  try {
    // 1. 查找匿名用户
    const anonymousUser = await query(
      'SELECT id FROM users WHERE device_id = $1 AND user_type = $2',
      [deviceId, 'anonymous']
    );

    if (anonymousUser.rows.length === 0) {
      console.log(`ℹ️  No anonymous user found for device ${deviceId}`);
      return;
    }

    const anonymousUserId = anonymousUser.rows[0].id;
    console.log(`🔄 Migrating data from anonymous user ${anonymousUserId} to ${targetUserId}`);

    // 2. 迁移历史记录（排除已存在的重复项）
    const historyResult = await query(`
      INSERT INTO user_history (user_id, insight_id, viewed_at, last_viewed_at, view_count)
      SELECT $1, insight_id, viewed_at, last_viewed_at, view_count
      FROM user_history
      WHERE user_id = $2
      ON CONFLICT (user_id, insight_id) DO UPDATE SET
        last_viewed_at = GREATEST(user_history.last_viewed_at, EXCLUDED.last_viewed_at),
        view_count = user_history.view_count + EXCLUDED.view_count
    `, [targetUserId, anonymousUserId]);

    console.log(`✅ Migrated history records`);

    // 3. 迁移收藏（排除重复项）
    const favoritesResult = await query(`
      INSERT INTO user_favorites (user_id, insight_id, created_at)
      SELECT $1, insight_id, created_at
      FROM user_favorites
      WHERE user_id = $2
      ON CONFLICT (user_id, insight_id) DO NOTHING
    `, [targetUserId, anonymousUserId]);

    console.log(`✅ Migrated favorites`);

    // 4. 删除匿名用户（级联删除会清理其历史记录）
    await query('DELETE FROM users WHERE id = $1', [anonymousUserId]);
    console.log(`✅ Deleted anonymous user ${anonymousUserId}`);

    console.log(`🎉 Data migration complete: ${deviceId} → ${targetUserId}`);
  } catch (error) {
    console.error('❌ Data migration failed:', error);
    // 不抛出错误，让登录继续（数据迁移失败不应阻止登录）
  }
}
```

---

## 更新后的认证中间件

```typescript
// backend/src/middleware/auth.ts

import jwt from 'jsonwebtoken';

export function authenticateUser(req: Request, res: Response, next: NextFunction) {
  // 优先使用 JWT token (已登录用户)
  const authHeader = req.header('Authorization');
  if (authHeader?.startsWith('Bearer ')) {
    const token = authHeader.substring(7);
    try {
      const decoded = jwt.verify(token, process.env.JWT_SECRET!) as JWTPayload;
      req.userId = decoded.userId;
      req.userType = decoded.userType;
      return next();
    } catch (error) {
      return res.status(401).json({ error: 'Invalid token' });
    }
  }

  // 降级到 X-User-Id (仅用于匿名用户)
  const userId = req.header('X-User-Id');
  if (userId) {
    const uuidRegex = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;
    if (uuidRegex.test(userId)) {
      req.userId = userId;
      req.userType = 'anonymous';
      return next();
    }
  }

  return res.status(401).json({
    error: 'Unauthorized',
    message: 'Missing authentication. Provide Bearer token or X-User-Id header.',
  });
}
```

---

## 用户体验流程

### 场景 1: 新用户（未注册）

```
1. 用户首次打开 App
   ↓
2. App 生成 device_id，调用 POST /api/auth/anonymous
   ↓
3. 后端创建匿名用户（user_type = 'anonymous'）
   ↓
4. 用户可以查看视频、添加历史记录（无需登录）
   ↓
5. 所有 API 请求使用 X-User-Id header
```

### 场景 2: 匿名用户 → 注册登录

```
1. 用户点击 "Sign in with Apple"
   ↓
2. 获取 Apple identityToken
   ↓
3. 调用 POST /api/auth/apple，传递 device_id
   ↓
4. 后端：
   - 验证 identityToken
   - 创建正式用户（user_type = 'registered'）
   - 迁移匿名用户的历史/收藏到正式用户
   - 删除匿名用户
   - 返回 JWT token
   ↓
5. App 保存 JWT token 到 Keychain
   ↓
6. 后续请求使用 Authorization: Bearer <token>
   ↓
7. 用户在新设备登录时，会看到所有历史数据（云端同步）
```

### 场景 3: 已注册用户换设备

```
1. 用户在新设备登录
   ↓
2. 调用 POST /api/auth/apple（无 device_id，因为新设备）
   ↓
3. 后端返回 JWT token
   ↓
4. App 使用 token 请求历史记录
   ↓
5. 云端数据自动同步到新设备 ✅
```

---

## 收费策略的影响

### Free Tier: 10 Favorites Limit

```typescript
// 匿名用户和正式用户共享同一限制逻辑
app.post('/api/users/favorites/:insightId', authenticateUser, async (req, res) => {
  const userId = req.userId!;

  // 获取用户订阅等级
  const user = await query('SELECT subscription_tier FROM users WHERE id = $1', [userId]);
  const tier = user.rows[0].subscription_tier;

  // 计算收藏数量
  const count = await query(
    'SELECT COUNT(*) FROM user_favorites WHERE user_id = $1',
    [userId]
  );

  const limit = tier === 'premium' ? 999999 : 10;

  if (parseInt(count.rows[0].count) >= limit) {
    return res.status(403).json({
      error: 'FAVORITES_LIMIT_REACHED',
      message: '已达免费收藏上限（10个）。升级至 Pro 解锁无限收藏！',
      currentCount: limit,
    });
  }

  // 添加收藏...
});
```

**好处**:
- 匿名用户也受限于 10 个收藏 → 引导注册
- 注册后数据迁移，计数保留
- 升级 Pro 后，立即解锁无限收藏

---

## 迁移步骤总结

### Phase 1: MVP (当前)
- ✅ 使用 X-User-Id header（临时方案）
- ⚠️ 安全性低，仅用于开发测试

### Phase 2: 匿名用户支持
1. ✅ 修改 users 表，增加 `user_type` 和 `device_id`
2. ✅ 实现 `POST /api/auth/anonymous` 接口
3. ✅ iOS 端生成并保存 device_id
4. ✅ 首次启动自动创建匿名用户

### Phase 3: 正式登录 + 数据迁移
1. ✅ 实现 `POST /api/auth/apple`（含数据迁移逻辑）
2. ✅ 实现 `migrateAnonymousData()` 函数
3. ✅ 更新认证中间件支持 JWT token
4. ✅ iOS 端实现 Apple Sign-In 流程

### Phase 4: 完整认证系统
1. ⏳ 添加 Google OAuth
2. ⏳ 添加 WeChat OAuth
3. ⏳ 实现 token 刷新机制
4. ⏳ 添加账号删除功能

---

## 优势总结

| 特性 | 纯匿名方案 | 强制登录方案 | 匿名→注册迁移方案 ✅ |
|------|-----------|-------------|---------------------|
| **无障碍体验** | ✅ 立即使用 | ❌ 需先注册 | ✅ 立即使用 |
| **数据安全** | ❌ 无验证 | ✅ 完全验证 | ✅ 登录后验证 |
| **跨设备同步** | ❌ 无法同步 | ✅ 完全同步 | ✅ 登录后同步 |
| **数据保留** | ❌ 卸载丢失 | ✅ 云端保存 | ✅ 登录后保存 |
| **转化率** | ❌ 无引导 | ❌ 门槛高 | ✅ 平滑过渡 |
| **收费引导** | ⚠️ 难执行 | ✅ 易执行 | ✅ 自然引导 |

---

## 推荐实施顺序

### MVP Launch (本周)
1. **保留当前 X-User-Id 方案**（仅用于内部测试）
2. 添加数据库字段 `user_type`, `device_id`
3. 实现 `POST /api/auth/anonymous`
4. iOS 实现设备 ID 生成和匿名注册

### Post-MVP (2周内)
1. 实现 Apple Sign-In 完整流程
2. 实现数据迁移逻辑
3. 更新认证中间件支持 JWT
4. 测试匿名→正式用户转换流程

### Phase 2 (1个月内)
1. Google OAuth
2. WeChat OAuth
3. Token 刷新机制

---

**结论**: 推荐使用 **匿名用户 + 数据迁移** 方案，既保证了 MVP 快速上线，又为未来的正式认证系统预留了平滑升级路径。

