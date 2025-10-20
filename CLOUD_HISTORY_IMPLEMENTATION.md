# Cloud-Based User History Implementation

**Status**: ✅ Backend Complete | ⚠️ iOS Integration Pending
**Date**: 2025-10-18
**Session**: Cloud Storage Migration

---

## Overview

Migrated from local UserDefaults storage to cloud-based user history and favorites system. This enables:

1. **User Isolation**: Each user has their own history/favorites
2. **Cross-Device Sync**: Access history from any device
3. **Analytics**: Track view counts and patterns
4. **Freemium Enforcement**: Server-side validation of 10-favorite limit

---

## Database Schema

### New Table: `user_history`

```sql
CREATE TABLE user_history (
  id UUID PRIMARY KEY,
  user_id UUID REFERENCES users(id),
  insight_id UUID REFERENCES insights(id),
  viewed_at TIMESTAMP,          -- First view time
  last_viewed_at TIMESTAMP,     -- Most recent view (for sorting)
  view_count INT DEFAULT 1,     -- Number of views (analytics)
  UNIQUE(user_id, insight_id)
);
```

**Key Features**:
- Automatic deduplication via UNIQUE constraint
- UPSERT logic: viewing same insight updates `last_viewed_at` and increments `view_count`
- Indexed on `(user_id, last_viewed_at DESC)` for fast sorted queries

### Existing Table: `user_favorites`

```sql
CREATE TABLE user_favorites (
  id UUID PRIMARY KEY,
  user_id UUID REFERENCES users(id),
  insight_id UUID REFERENCES insights(id),
  created_at TIMESTAMP,
  UNIQUE(user_id, insight_id)
);
```

---

## Backend API Endpoints

### Authentication

**MVP**: Simple header-based authentication
```http
X-User-Id: <user-uuid>
```

**Phase 2**: Will implement JWT tokens with Apple/Google/WeChat OAuth

---

### User Management

#### 1. Create Test User (Development Only)

```http
POST /api/users/test
Content-Type: application/json

{
  "email": "test@example.com"
}
```

**Response**:
```json
{
  "success": true,
  "user": {
    "id": "55c245b0-a3a1-42ad-8b2d-cc9d7777cefd",
    "email": "test@example.com",
    "subscriptionTier": "free"
  },
  "message": "Test user created successfully. Use this ID in X-User-Id header."
}
```

#### 2. Get User Profile

```http
GET /api/users/me
X-User-Id: <user-uuid>
```

**Response**:
```json
{
  "success": true,
  "profile": {
    "id": "55c245b0-...",
    "email": "test@example.com",
    "subscriptionTier": "free",
    "subscriptionExpiresAt": null,
    "favoritesCount": 3,
    "favoritesLimit": 10
  }
}
```

---

### History Endpoints

#### 1. Get User History (Paginated)

```http
GET /api/users/history?limit=100&offset=0
X-User-Id: <user-uuid>
```

**Query Parameters**:
- `limit` (default: 100): Items per page
- `offset` (default: 0): Pagination offset
- `recent=true`: Only last 7 days

**Response**:
```json
{
  "success": true,
  "history": [
    {
      "id": "history-record-uuid",
      "insight_id": "insight-uuid",
      "viewed_at": "2025-10-18T10:00:00Z",
      "last_viewed_at": "2025-10-18T15:30:00Z",
      "view_count": 3,

      // Insight data
      "title": "AI's Impact on Product Design",
      "tldr": "A summary of how AI is transforming...",
      "layer2_insights": [...],
      "layer3_content": {...},
      "created_at": "2025-10-15T...",

      // Source data
      "source_id": "source-uuid",
      "source_url": "https://youtube.com/watch?v=...",
      "source_type": "youtube",
      "video_title": "Original YouTube Title",
      "channel_name": "Channel Name",
      "thumbnail_url": "https://...",
      "duration_seconds": 1200
    }
  ],
  "pagination": {
    "total": 42,
    "limit": 100,
    "offset": 0,
    "hasMore": false
  }
}
```

#### 2. Add to History

```http
POST /api/users/history/:insightId
X-User-Id: <user-uuid>
```

**Response**:
```json
{
  "success": true,
  "message": "Added to history successfully"
}
```

**Behavior**:
- If first view: Creates new record with `view_count = 1`
- If already viewed: Updates `last_viewed_at` to NOW, increments `view_count`

#### 3. Remove from History

```http
DELETE /api/users/history/:insightId
X-User-Id: <user-uuid>
```

#### 4. Clear All History

```http
DELETE /api/users/history
X-User-Id: <user-uuid>
```

---

### Favorites Endpoints

#### 1. Get Favorites

```http
GET /api/users/favorites
X-User-Id: <user-uuid>
```

**Response**: Same structure as history endpoint

#### 2. Add to Favorites (With Freemium Check)

```http
POST /api/users/favorites/:insightId
X-User-Id: <user-uuid>
```

**Success Response**:
```json
{
  "success": true,
  "message": "Added to favorites successfully",
  "currentCount": 4,
  "limit": 10
}
```

**Freemium Limit Error (HTTP 403)**:
```json
{
  "error": "FAVORITES_LIMIT_REACHED",
  "message": "已达免费收藏上限（10个）。升级至 Pro 解锁无限收藏！",
  "currentCount": 10,
  "limit": 10
}
```

#### 3. Remove from Favorites

```http
DELETE /api/users/favorites/:insightId
X-User-Id: <user-uuid>
```

#### 4. Check if Favorited

```http
GET /api/users/favorites/:insightId/check
X-User-Id: <user-uuid>
```

**Response**:
```json
{
  "success": true,
  "isFavorited": true
}
```

---

## Backend Services

### 1. `userHistoryService.ts`

**Functions**:
- `addToHistory(userId, insightId)` - Add/update history record
- `getUserHistory(userId, limit, offset)` - Get paginated history
- `getRecentHistory(userId)` - Last 7 days only
- `removeFromHistory(userId, insightId)` - Remove single item
- `clearUserHistory(userId)` - Clear all history
- `getHistoryCount(userId)` - Total count for pagination

**Database Query**:
```typescript
// Full insight + source JOIN for rich data
SELECT
  uh.id, uh.insight_id, uh.viewed_at, uh.last_viewed_at, uh.view_count,
  i.title, i.tldr, i.layer2_insights, i.layer3_content,
  s.url, s.title as video_title, s.channel_name, s.thumbnail_url
FROM user_history uh
INNER JOIN insights i ON uh.insight_id = i.id
INNER JOIN sources s ON i.source_id = s.id
WHERE uh.user_id = $1
ORDER BY uh.last_viewed_at DESC
LIMIT $2 OFFSET $3
```

### 2. `userService.ts`

**Functions**:
- `getOrCreateUser(userId)` - Auto-create users on first request
- `getUserProfile(userId)` - Get profile with favorites count
- `createTestUser(email)` - For development/testing

### 3. `middleware/auth.ts`

**MVP Authentication**:
- Validates `X-User-Id` header format (UUID)
- Attaches `req.userId` for downstream handlers
- Returns 401 if missing or invalid

**Phase 2 Plan**:
- JWT token validation
- Apple Sign-In integration
- Google OAuth integration
- WeChat OAuth integration

---

## iOS Integration (Next Step)

### Current Implementation (UserDefaults)

```swift
// XCode/InsightSphere/InsightSphere/Services/StorageService.swift
class StorageService {
    private let defaults = UserDefaults.standard
    private let historyKey = "com.insightsphere.history"

    func getHistory() -> [Insight] {
        // Decodes from local UserDefaults
    }

    func addToHistory(_ insight: Insight) {
        // Saves to local UserDefaults
    }
}
```

**Issues**:
- ❌ No user isolation (all users share history on same device)
- ❌ No cloud sync (can't access from other devices)
- ❌ No analytics (can't track view counts)

### Required Changes

1. **Add API client for history/favorites**:

```swift
// XCode/InsightSphere/InsightSphere/Services/InsightService.swift
func addToHistory(insightId: String) async throws {
    let url = URL(string: "\(APIConfig.baseURL)/api/users/history/\(insightId)")!
    var request = URLRequest(url: url)
    request.httpMethod = "POST"
    request.setValue(userId, forHTTPHeaderField: "X-User-Id")

    let (_, response) = try await URLSession.shared.data(for: request)
    // Handle response
}

func getUserHistory() async throws -> [HistoryItem] {
    let url = URL(string: "\(APIConfig.baseURL)/api/users/history?recent=true")!
    var request = URLRequest(url: url)
    request.setValue(userId, forHTTPHeaderField: "X-User-Id")

    let (data, _) = try await URLSession.shared.data(for: request)
    let response = try JSONDecoder().decode(HistoryResponse.self, from: data)
    return response.history
}
```

2. **Update StorageService to use API**:

```swift
class StorageService {
    static let shared = StorageService()
    private let insightService = InsightService()

    // Keep UserDefaults as offline cache
    private let defaults = UserDefaults.standard

    func addToHistory(_ insight: Insight) {
        // 1. Save to local cache immediately (optimistic update)
        saveToLocalCache(insight)

        // 2. Sync to cloud in background
        Task {
            try? await insightService.addToHistory(insightId: insight.id)
        }
    }

    func getHistory() async throws -> [Insight] {
        // 1. Try fetch from cloud first
        let cloudHistory = try await insightService.getUserHistory()

        // 2. Update local cache
        updateLocalCache(cloudHistory)

        return cloudHistory
    }
}
```

3. **Add user ID management**:

```swift
// XCode/InsightSphere/InsightSphere/Utils/UserManager.swift
class UserManager {
    static let shared = UserManager()

    var userId: String? {
        get { UserDefaults.standard.string(forKey: "user_id") }
        set { UserDefaults.standard.set(newValue, forKey: "user_id") }
    }

    func ensureUserId() async throws -> String {
        if let existing = userId {
            return existing
        }

        // Create test user for MVP
        let user = try await createTestUser()
        userId = user.id
        return user.id
    }
}
```

4. **Update HistoryView to fetch from cloud**:

```swift
struct HistoryView: View {
    @State private var history: [Insight] = []
    @State private var isLoading = false

    var body: some View {
        // UI code...
    }

    private func loadHistory() {
        isLoading = true

        Task {
            do {
                let userId = try await UserManager.shared.ensureUserId()
                history = try await StorageService.shared.getHistory()
            } catch {
                print("❌ Failed to load history: \(error)")
            }
            isLoading = false
        }
    }
}
```

---

## Testing

### 1. Create Test User

```bash
curl -X POST http://localhost:3000/api/users/test \
  -H "Content-Type: application/json" \
  -d '{"email": "test@insightsphere.com"}'
```

**Response**:
```json
{
  "success": true,
  "user": {
    "id": "55c245b0-a3a1-42ad-8b2d-cc9d7777cefd",
    "email": "test@insightsphere.com",
    "subscriptionTier": "free"
  }
}
```

### 2. Get History (Initially Empty)

```bash
curl http://localhost:3000/api/users/history \
  -H "X-User-Id: 55c245b0-a3a1-42ad-8b2d-cc9d7777cefd"
```

**Response**:
```json
{
  "success": true,
  "history": [],
  "pagination": { "total": 0, "limit": 100, "offset": 0, "hasMore": false }
}
```

### 3. Add Insight to History

First, get an insight ID from database:

```bash
# Get all insights
curl http://localhost:3000/api/sources/stats
```

Then add to history:

```bash
curl -X POST http://localhost:3000/api/users/history/<insight-id> \
  -H "X-User-Id: 55c245b0-a3a1-42ad-8b2d-cc9d7777cefd"
```

### 4. Verify History Updated

```bash
curl http://localhost:3000/api/users/history \
  -H "X-User-Id: 55c245b0-a3a1-42ad-8b2d-cc9d7777cefd"
```

---

## Benefits vs UserDefaults

| Feature | UserDefaults (Old) | Cloud API (New) |
|---------|-------------------|-----------------|
| **User Isolation** | ❌ Shared per device | ✅ Per user ID |
| **Cross-Device Sync** | ❌ No | ✅ Yes |
| **Analytics** | ❌ No view counts | ✅ Track views |
| **Freemium Enforcement** | ⚠️ Client-side (can bypass) | ✅ Server-side |
| **Offline Support** | ✅ Always works | ⚠️ Needs network (can add offline cache) |
| **Data Migration** | ❌ Lost on uninstall | ✅ Persists in cloud |

---

## Next Steps

1. **Update iOS StorageService**:
   - Add API client methods
   - Replace UserDefaults reads with API calls
   - Keep UserDefaults as offline cache (optional)

2. **Add User Authentication**:
   - Generate user ID on first launch
   - Store in Keychain (secure)
   - Add to all API requests

3. **Handle Offline Mode**:
   - Cache API responses locally
   - Queue writes when offline
   - Sync when back online

4. **Phase 2 - Real Authentication**:
   - Implement Apple Sign-In
   - Add Google OAuth
   - Add WeChat OAuth
   - Replace X-User-Id with JWT tokens

---

## Cost Impact

### Database Storage

- **user_history table**: ~500 bytes per record
- **Estimate**: 1,000 users × 100 history items = 50MB → Negligible cost
- **Supabase Pro**: 8GB included → Plenty of headroom

### API Calls

- **Read history**: 1 query per app open (~3 queries/day/user)
- **Add to history**: 1 query per insight viewed (~5/day/user)
- **Total**: 1,000 users × 8 queries/day = 8,000 queries/day
- **Cost**: Free tier covers millions of queries/month

### Conclusion

Cloud-based history has **minimal cost impact** but provides **huge UX benefits**.

---

## Files Modified

### Backend
- `backend/migrations/004_add_user_history.sql` - New migration
- `backend/src/services/userHistoryService.ts` - History CRUD operations
- `backend/src/services/userService.ts` - User management
- `backend/src/middleware/auth.ts` - Authentication middleware
- `backend/src/index.ts` - 11 new API endpoints

### iOS (To Be Modified)
- `XCode/InsightSphere/InsightSphere/Services/StorageService.swift` - Replace UserDefaults with API
- `XCode/InsightSphere/InsightSphere/Services/InsightService.swift` - Add history API methods
- `XCode/InsightSphere/InsightSphere/Views/HistoryView.swift` - Use async API calls
- `XCode/InsightSphere/InsightSphere/Views/VaultView.swift` - Use favorites API
- `XCode/InsightSphere/InsightSphere/Utils/UserManager.swift` - New file for user ID management

---

**End of Documentation**
