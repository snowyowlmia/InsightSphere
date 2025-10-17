# InsightSphere - Project Context for Claude

**Last Updated**: 2025-10-15
**Current Phase**: Backend Integration Complete, Starting iOS Development
**Status**: End-to-end pipeline ready (Video URL → Transcript → Database)

---

## Project Overview

InsightSphere is an AI-powered iOS app that transforms long-form video/podcast content into structured, progressive disclosure insights using Claude AI. The app extracts transcripts from YouTube videos and podcast RSS feeds, then generates three layers of content:

1. **Layer 1 (10s)**: Quick scan - Title + TLDR
2. **Layer 2 (90s)**: Core insights - 4-6 key takeaways with icons
3. **Layer 3 (5min)**: Deep dive - Full analysis with examples

---

## Current MVP Requirements

### Core Features (Must Have)
1. **Home Screen**:
   - URL input field (YouTube/Podcast RSS)
   - "Generate Insights" button
   - Featured Collections grid (pre-processed content)
   - Bottom tab navigation: Home | History | Vault | Settings

2. **Insight Generation Flow**:
   - User pastes URL → Checks cache (URL hash)
   - If cached: Instant return of existing insight
   - If new: Process transcript → Generate with Claude → Store in DB
   - Navigate to progressive disclosure detail view

3. **Progressive Disclosure Detail**:
   - Collapsible 3-layer structure
   - Share functionality
   - Save to favorites

4. **Multi-User Support**:
   - Authentication: Apple ID, Gmail, WeChat
   - Cloud database for cross-user caching
   - User-specific favorites and history

5. **Freemium Model**:
   - Free tier: ≤10 saved favorites
   - Premium: Unlimited favorites
   - Paywall triggers at 11th favorite

### Explicitly Excluded from MVP
- Smart recommendations
- Personalized feeds based on user history
- Embedding-based content similarity
- Trending/popular insights ranking
- Channel subscriptions with auto-notifications (designed for Phase 2, see database schema)

---

## Design System (Match samplepages/*)

### Colors
```swift
// Morandi Blue Design System
struct AppColors {
    static let primary = Color(hex: "#34C3EB")           // 明亮青蓝色 - 主色
    static let primaryDark = Color(hex: "#1A9AC7")       // 深青蓝色 - 用于悬停/按下状态
    static let backgroundLight = Color(hex: "#F0F8FC")   // 浅青蓝背景 - 带主色色调
    static let cardLight = Color(hex: "#FFFFFF")         // 纯白卡片背景
    static let textPrimary = Color(hex: "#0F172A")       // 深色文字 - 主要内容
    static let textSecondary = Color(hex: "#475569")     // 中灰文字 - 次要内容
    static let textLight = Color(hex: "#94A3B8")         // 浅灰文字 - 辅助信息
}
```

### Typography
- **Primary Font**: Manrope (display and body)
- **Title**: 24px, bold
- **Subtitle**: 16px, regular
- **Body**: 14px, regular

### Layout Patterns
- **Cards**: Rounded corners (12px), subtle shadows
- **Bottom Navigation**: Fixed, 4 tabs with icons
- **Progressive Disclosure**: Nested `<details>` structure with icons

---

## Backend Integration Status (2025-10-15)

### ✅ Complete End-to-End Pipeline

**Architecture**:
```
iOS App / Web Frontend
   ↓
POST /api/insights/generate (Backend - Port 3000)
   ↓
Check PostgreSQL Cache (URL Hash)
   ├─ Cache Hit → Return Instantly
   └─ Cache Miss ↓
      GET /transcript/url/{url} (Python Service - Port 8000)
         ├─ Method 1: YouTube Transcript API (Free)
         ├─ Method 3: OpenAI Whisper ($0.006/min, <25MB)
         └─ Method 4: Azure Speech ($0.006/min, >25MB, Free F0 tier)
      ↓
      Store in PostgreSQL (sources table)
      ↓
      Return to iOS App
```

### Components Implemented

#### 1. Transcript Service (Python - Port 8000)
**File**: [transcript-service/main_final.py](transcript-service/main_final.py)
**Status**: ✅ Production Ready

**Three-Tier Fallback Strategy**:
1. **youtube-transcript-api 1.2.3** (Primary)
   - Speed: 1-2 seconds
   - Cost: $0 (free)
   - Coverage: ~80% (videos with subtitles)

2. **OpenAI Whisper** (Secondary - removed Method 2)
   - Speed: 30-120 seconds
   - Cost: $0.006/minute
   - File limit: 25MB (64kbps, 16kHz, mono)

3. **Azure AI Speech** (Tertiary - for >25MB files)
   - Speed: Similar to Whisper
   - Cost: Free F0 tier (5 hours/month), then $0.006/minute
   - File limit: 1GB

**Caching**: Local file-based cache (30-day TTL), SHA-256 URL hash
**Endpoints**:
- `GET /transcript/url/{url}` - Get transcript with all params
- `GET /health` - Service health check

#### 2. Backend API (TypeScript - Port 3000)
**File**: [backend/src/index.ts](backend/src/index.ts)
**Status**: ✅ Production Ready

**Services Implemented**:
- [transcriptService.ts](backend/src/services/transcriptService.ts) - Calls Python service
  - 5-minute timeout for Whisper processing
  - Support for `enable_whisper` and `use_cache` params
  - Azure Speech source type support

- [sourceService.ts](backend/src/services/sourceService.ts) - Database operations
  - URL hash-based deduplication (SHA-256)
  - Auto-detects source type (YouTube vs Podcast)
  - Stores transcripts with metadata

**API Endpoints**:
```typescript
POST /api/insights/generate
  Body: { url: string }
  Response: {
    success: boolean,
    cached: boolean,
    sourceId: string,
    transcript: {
      length: number,
      source: 'youtube_manual' | 'youtube_auto' | 'whisper' | 'azure_speech',
      language: string,
      cost: number
    }
  }

GET /api/sources/check?url={url}
  Response: { exists: boolean, sourceId?: string, cached: boolean }

GET /api/sources/stats
  Response: {
    totalSources, youtubeCount, podcastCount,
    totalCost, whisperCount, azureSpeechCount
  }
```

#### 3. Database (PostgreSQL)
**Schema**: `sources` table with URL hash indexing
**Features**:
- Automatic deduplication (same video, different URL formats)
- Cost tracking (Whisper/Azure usage)
- Transcript source tracking

**Test Results** (Video: https://www.youtube.com/watch?v=jMfuV-m-R_w):
```json
{
  "success": true,
  "cached": false,
  "sourceId": "56a0056e-abf3-4cad-aa2e-52a9b7afe50b",
  "transcript": {
    "length": 13056,
    "source": "whisper",
    "cost": 0.236
  }
}
```

**Database Stats**:
- Total sources: 1
- Total cost: $0.2359
- Whisper count: 1

### Cost Projections
- **Current** (10 DAU, ~10-20 videos/day): $10-20/month
- **Target** (100 DAU, ~100 videos/day): $54-108/month (with dual caching)
- **Savings**: 50% from Python cache + 50% from database cache = 75% total savings

---

## Architecture Decisions

### Database Schema (PostgreSQL)

```sql
-- Users table (multi-auth support)
CREATE TABLE users (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  email TEXT UNIQUE,
  wechat_openid TEXT UNIQUE,
  apple_id TEXT UNIQUE,
  google_id TEXT UNIQUE,
  subscription_tier VARCHAR(20) DEFAULT 'free',
  subscription_expires_at TIMESTAMP,
  created_at TIMESTAMP DEFAULT NOW(),
  updated_at TIMESTAMP DEFAULT NOW()
);

-- Channels table (for future subscription feature, Phase 2)
CREATE TABLE channels (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  platform VARCHAR(20) NOT NULL,  -- 'youtube' | 'podcast_rss' | 'spotify'
  channel_id TEXT UNIQUE NOT NULL,  -- YouTube channel ID or RSS feed URL hash
  channel_url TEXT NOT NULL,  -- https://www.youtube.com/@lexfridman
  channel_name TEXT NOT NULL,
  channel_avatar_url TEXT,
  channel_description TEXT,
  subscriber_count INT DEFAULT 0,  -- Platform subscriber count (optional)

  -- Crawling status (for Phase 2 auto-monitoring)
  last_checked_at TIMESTAMP,
  check_interval_hours INT DEFAULT 24,  -- How often to check for new content
  is_active BOOLEAN DEFAULT true,  -- Whether to continue monitoring

  created_at TIMESTAMP DEFAULT NOW(),
  updated_at TIMESTAMP DEFAULT NOW()
);
CREATE INDEX idx_channels_platform_channel_id ON channels(platform, channel_id);
CREATE INDEX idx_channels_last_checked ON channels(last_checked_at) WHERE is_active = true;

-- Sources table (URL deduplication via hash)
CREATE TABLE sources (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  url TEXT UNIQUE NOT NULL,
  url_hash TEXT UNIQUE NOT NULL,  -- SHA-256 for fast lookup
  source_type VARCHAR(20) NOT NULL,  -- 'youtube' | 'podcast'
  title TEXT,
  channel_name TEXT,
  channel_id UUID REFERENCES channels(id),  -- Link to channels table (nullable for MVP)
  duration_seconds INT,
  thumbnail_url TEXT,
  transcript_text TEXT NOT NULL,
  transcript_source VARCHAR(20),  -- 'youtube_manual' | 'youtube_auto' | 'whisper'
  whisper_cost_usd DECIMAL(10,4) DEFAULT 0,
  processed_at TIMESTAMP DEFAULT NOW(),
  created_at TIMESTAMP DEFAULT NOW()
);
CREATE INDEX idx_sources_url_hash ON sources(url_hash);
CREATE INDEX idx_sources_channel_id ON sources(channel_id);

-- Insights table
CREATE TABLE insights (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  source_id UUID NOT NULL REFERENCES sources(id) ON DELETE CASCADE,
  title TEXT NOT NULL,
  tldr TEXT NOT NULL,
  layer2_insights JSONB NOT NULL,  -- Array of {icon, title, content}
  layer3_content JSONB NOT NULL,   -- Full structured analysis
  generation_status VARCHAR(20) DEFAULT 'completed',  -- 'processing' | 'completed' | 'failed'
  generation_cost_usd DECIMAL(10,4) DEFAULT 0,
  created_at TIMESTAMP DEFAULT NOW(),
  UNIQUE(source_id)
);
CREATE INDEX idx_insights_source_id ON insights(source_id);

-- User favorites (paywall enforcement)
CREATE TABLE user_favorites (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  insight_id UUID NOT NULL REFERENCES insights(id) ON DELETE CASCADE,
  created_at TIMESTAMP DEFAULT NOW(),
  UNIQUE(user_id, insight_id)
);
CREATE INDEX idx_user_favorites_user_id ON user_favorites(user_id);

-- Collections (curated content)
CREATE TABLE collections (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  name TEXT NOT NULL,
  name_zh TEXT,
  description TEXT,
  category VARCHAR(50),
  is_featured BOOLEAN DEFAULT false,
  sort_order INT DEFAULT 0,
  created_at TIMESTAMP DEFAULT NOW()
);

-- Collection items
CREATE TABLE collection_items (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  collection_id UUID NOT NULL REFERENCES collections(id) ON DELETE CASCADE,
  insight_id UUID NOT NULL REFERENCES insights(id) ON DELETE CASCADE,
  sort_order INT DEFAULT 0,
  created_at TIMESTAMP DEFAULT NOW(),
  UNIQUE(collection_id, insight_id)
);

-- User subscriptions (Phase 2 feature)
CREATE TABLE user_subscriptions (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  channel_id UUID NOT NULL REFERENCES channels(id) ON DELETE CASCADE,

  -- Subscription preferences
  notify_on_new_content BOOLEAN DEFAULT true,
  auto_generate_insights BOOLEAN DEFAULT false,  -- Auto-generate insights (may incur costs)

  subscribed_at TIMESTAMP DEFAULT NOW(),
  last_notified_at TIMESTAMP,

  UNIQUE(user_id, channel_id)
);
CREATE INDEX idx_user_subscriptions_user_id ON user_subscriptions(user_id);
CREATE INDEX idx_user_subscriptions_channel_id ON user_subscriptions(channel_id);

-- User notifications (Phase 2 feature)
CREATE TABLE user_notifications (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  source_id UUID NOT NULL REFERENCES sources(id) ON DELETE CASCADE,
  channel_id UUID NOT NULL REFERENCES channels(id) ON DELETE CASCADE,

  notification_type VARCHAR(20) DEFAULT 'new_video',  -- 'new_video' | 'insight_ready'
  title TEXT NOT NULL,
  message TEXT,
  thumbnail_url TEXT,

  is_read BOOLEAN DEFAULT false,
  read_at TIMESTAMP,
  created_at TIMESTAMP DEFAULT NOW()
);
CREATE INDEX idx_user_notifications_user_id_unread ON user_notifications(user_id, is_read);
CREATE INDEX idx_user_notifications_created_at ON user_notifications(created_at DESC);
```

### URL Deduplication Strategy

```typescript
// Server-side URL normalization and hashing
function normalizeUrl(url: string): string {
  const parsed = new URL(url);

  // YouTube normalization
  if (parsed.hostname.includes('youtube.com') || parsed.hostname === 'youtu.be') {
    const videoId = extractYouTubeVideoId(url);
    return `https://www.youtube.com/watch?v=${videoId}`;
  }

  // Podcast RSS normalization
  return url.toLowerCase().trim();
}

function generateUrlHash(url: string): string {
  const normalized = normalizeUrl(url);
  return crypto.createHash('sha256').update(normalized).digest('hex');
}

// Before processing any URL:
const urlHash = generateUrlHash(userInputUrl);
const existing = await db.query('SELECT * FROM sources WHERE url_hash = $1', [urlHash]);
if (existing.rows.length > 0) {
  return { cached: true, sourceId: existing.rows[0].id };
}
```

**Why this matters**: User A processes `https://youtu.be/abc123`, User B pastes `https://www.youtube.com/watch?v=abc123` → Same hash → Instant cached result.

### Transcript Priority Strategy (Cost Optimization)

```typescript
async function getTranscript(youtubeUrl: string): Promise<TranscriptResult> {
  const videoId = extractVideoId(youtubeUrl);

  // Priority 1: Manual subtitles (free, best quality)
  try {
    const manual = await youtube.getManualSubtitles(videoId);
    if (manual) {
      return { text: manual, source: 'youtube_manual', cost: 0 };
    }
  } catch (error) {
    console.log('No manual subtitles available');
  }

  // Priority 2: Auto-generated subtitles (free, good quality)
  try {
    const auto = await youtube.getAutoGeneratedSubtitles(videoId);
    if (auto) {
      return { text: auto, source: 'youtube_auto', cost: 0 };
    }
  } catch (error) {
    console.log('No auto-generated subtitles available');
  }

  // Priority 3: Whisper API (paid, $0.006/min)
  const audioBuffer = await downloadYouTubeAudio(videoId);
  const whisperResult = await openai.audio.transcriptions.create({
    file: audioBuffer,
    model: 'whisper-1'
  });

  const durationMinutes = audioBuffer.duration / 60;
  const cost = durationMinutes * 0.006;

  return {
    text: whisperResult.text,
    source: 'whisper',
    cost: cost
  };
}
```

**Cost Impact**:
- Assumption: 80% of YouTube videos have subtitles (manual or auto)
- 500 videos/month, avg 30 min each
- Pure Whisper: 500 × 30 × $0.006 = **$90/month**
- With priority strategy: 100 × 30 × $0.006 = **$18/month** → **80% savings**

### API Endpoints

```typescript
// Authentication
POST /api/auth/apple
  Body: { identityToken: string, user?: { email, name } }
  Response: { userId, token, subscription }

POST /api/auth/google
  Body: { idToken: string }
  Response: { userId, token, subscription }

POST /api/auth/wechat
  Body: { code: string }
  Response: { userId, token, subscription }

// Insight generation
POST /api/insights/generate
  Headers: Authorization: Bearer {token}
  Body: { url: string }
  Response: {
    insightId: string,
    status: 'cached' | 'processing',
    estimatedTime?: number  // seconds, if processing
  }

// Check cache before generating
GET /api/sources/check?url={url}
  Response: {
    exists: boolean,
    sourceId?: string,
    insightId?: string
  }

// Get insight details
GET /api/insights/:id
  Response: {
    id, title, tldr,
    layer2: Array<{ icon, title, content }>,
    layer3: { sections: Array<{ title, content }> },
    source: { url, title, channelName, thumbnailUrl }
  }

// Favorites (with paywall)
POST /api/insights/:id/favorite
  Headers: Authorization: Bearer {token}
  Response: {
    success: boolean,
    error?: 'FAVORITES_LIMIT_REACHED',
    currentCount: number,
    limit: number
  }

GET /api/favorites
  Headers: Authorization: Bearer {token}
  Response: { favorites: Array<Insight> }

DELETE /api/favorites/:insightId
  Headers: Authorization: Bearer {token}

// Collections
GET /api/collections/featured
  Response: { collections: Array<{ id, name, nameZh, category, insightCount }> }

GET /api/collections/:id/insights
  Response: {
    collection: { id, name, description },
    insights: Array<Insight>
  }

// User profile
GET /api/users/me
  Headers: Authorization: Bearer {token}
  Response: {
    id, email, subscriptionTier, subscriptionExpiresAt,
    favoritesCount, favoritesLimit
  }

// Channel subscriptions (Phase 2)
POST /api/channels/subscribe
  Headers: Authorization: Bearer {token}
  Body: { channelUrl: string, notifyOnNewContent?: boolean }
  Response: {
    success: boolean,
    channel: { id, name, platform, avatarUrl }
  }

GET /api/channels/subscriptions
  Headers: Authorization: Bearer {token}
  Response: {
    subscriptions: Array<{
      channel: { id, name, avatarUrl, platform },
      subscribedAt, notifyOnNewContent
    }>
  }

DELETE /api/channels/subscriptions/:channelId
  Headers: Authorization: Bearer {token}

// Notifications (Phase 2)
GET /api/notifications
  Headers: Authorization: Bearer {token}
  Query: ?unreadOnly=true&limit=50
  Response: {
    notifications: Array<{
      id, title, message, thumbnailUrl,
      channel: { name, avatarUrl },
      sourceUrl, isRead, createdAt
    }>,
    unreadCount: number
  }

POST /api/notifications/:id/read
  Headers: Authorization: Bearer {token}

POST /api/notifications/mark-all-read
  Headers: Authorization: Bearer {token}
```

### iOS Architecture (SwiftUI)

```
InsightSphere/
├── App/
│   ├── InsightSphereApp.swift
│   └── AppDelegate.swift
├── Models/
│   ├── User.swift
│   ├── Insight.swift
│   ├── Source.swift
│   └── Collection.swift
├── ViewModels/
│   ├── HomeViewModel.swift
│   ├── InsightDetailViewModel.swift
│   ├── FavoritesViewModel.swift
│   └── AuthViewModel.swift
├── Views/
│   ├── Home/
│   │   ├── HomeView.swift
│   │   ├── URLInputView.swift
│   │   ├── CollectionsGridView.swift
│   │   └── InsightCardView.swift
│   ├── InsightDetail/
│   │   ├── InsightDetailView.swift
│   │   ├── Layer1View.swift (TLDR)
│   │   ├── Layer2View.swift (Core Insights)
│   │   └── Layer3View.swift (Deep Dive)
│   ├── Favorites/
│   │   └── FavoritesView.swift
│   ├── Settings/
│   │   └── SettingsView.swift
│   └── Auth/
│       ├── LoginView.swift
│       └── PaywallView.swift
├── Services/
│   ├── APIClient.swift
│   ├── AuthService.swift
│   └── KeychainService.swift
├── Utils/
│   ├── Constants.swift
│   ├── Extensions.swift
│   └── DesignSystem.swift
└── Resources/
    └── Assets.xcassets
```

---

## Content Generation Process

### Prompt Template (Prompt.md)
The prompt follows a strict structure:
1. Role definition (AI insight analyst)
2. Progressive disclosure layers explanation
3. Output format (Markdown with specific structure)
4. Quality requirements (4-6 insights, 800-1200 words total)
5. Examples from 9prefered.txt

### Generation Workflow
1. Extract transcript from source
2. Combine Prompt.md + transcript
3. Send to Claude API (claude-3-5-sonnet-20241022)
4. Parse response into structured JSON
5. Store in database (layer2_insights, layer3_content as JSONB)

### Quality Standards (from 9prefered.txt)
- **Julie Zhuo - What Got You Here Won't Get You There**: 5 insights, ~1000 words
- **a16z Podcast - Gaming's Next Level**: 4 insights, ~850 words
- **Insight structure**: Icon + Title (8-12 words) + Content (150-250 words)
- **Writing style**: Clear, actionable, uses examples and quotes

---

## Cost Projections (Monthly)

### Assumptions
- 500 videos processed/month
- Average video duration: 30 minutes
- 80% have YouTube subtitles (manual or auto)
- Average transcript: 5,000 tokens
- Claude 3.5 Sonnet: $3/M input, $15/M output
- Average output: 2,000 tokens per insight

### Breakdown
1. **Transcript costs**:
   - YouTube subtitles (400 videos): $0
   - Whisper API (100 videos × 30 min): 100 × 30 × $0.006 = **$18**

2. **Claude API costs**:
   - Input: 500 × 5,000 tokens = 2.5M tokens → 2.5 × $3 = **$7.50**
   - Output: 500 × 2,000 tokens = 1M tokens → 1 × $15 = **$15**

3. **Infrastructure**:
   - Vercel Pro: **$20**
   - Supabase Pro: **$25**
   - Redis Cloud: **$0** (free tier)
   - BullMQ: $0 (self-hosted on Vercel)

**Total estimated cost**: $18 + $7.50 + $15 + $20 + $25 = **$85.50/month**

**Revenue target** (10% paid conversion):
- 1,000 MAU × 10% × $4.99/month = **$499/month** → Profitable at scale

---

## Key Files Reference

### Documentation
- **[PRD.md](PRD.md)**: Original product requirements document
- **[Prompt.md](Prompt.md)**: Template for Claude content generation
- **[PROJECT_ROADMAP.md](PROJECT_ROADMAP.md)**: 5-phase development plan
- **[PROGRESS_SUMMARY.md](PROGRESS_SUMMARY.md)**: Checkpoint before MVP pivot
- **[CLAUDE.md](CLAUDE.md)**: This file - complete context preservation

### Prototypes
- **[web-preview.html](web-preview.html)**: Interactive HTML/CSS/JS prototype (Phase 0)
- **[samplepages/](samplepages/)**: Design system reference (HTML/Tailwind)
  - `1welcome.html`: Onboarding flow
  - `4mainpage.html`: Home layout + bottom navigation
  - `5insights.html`: Progressive disclosure pattern
  - `7workspace.html`: Favorites list design

### Content Generation
- **[generate_prompts.py](generate_prompts.py)**: Script to combine Prompt.md + transcripts
- **[Transcript/](Transcript/)**: 11 raw transcript files from NoteGPT
- **[Generated/](Generated/)**: Prompt files + 4 generated examples
  - `generated_sam_altman.md`: 8 insights, OpenAI strategy
  - `generated_nathan_labenz.md`: 5 insights, AI progress debate
  - `generated_vibe_researching.md`: 6 insights, research methodology
  - `generated_intro_llm.md`: 6 insights, LLM fundamentals

### Code (iOS App)
- **[InsightSphere/](InsightSphere/)**: SwiftUI iOS project
  - Basic navigation structure created
  - Needs: URL input, API client, auth flows, progressive disclosure UI

---

## Technical Decisions Log

### Decision 1: PostgreSQL over MongoDB
**Reason**: Need ACID compliance for payment transactions, complex JOINs for collections, and strong schema validation. JSONB columns provide flexibility where needed.

### Decision 2: SHA-256 URL Hashing
**Reason**: Fast lookups (indexed), prevents duplicate processing, normalizes URL variations (youtu.be vs youtube.com).

### Decision 3: Three-Tier Transcript Priority
**Reason**: Cost optimization. YouTube subtitles are free and high quality. Whisper is expensive ($0.006/min) but necessary fallback.

### Decision 4: BullMQ for Job Queue
**Reason**: Reliable async processing, retry logic, progress tracking, scales horizontally.

### Decision 5: Freemium at 10 Favorites
**Reason**: Low enough to encourage upgrade, high enough to demonstrate value. User can experience full feature set before hitting paywall.

### Decision 6: No Smart Recommendations in MVP
**Reason**: Reduce scope, focus on core value (content generation). Requires user data, embeddings, ML models → Phase 3.

### Decision 7: Include Channel Schema in MVP Database
**Reason**: Even though subscriptions are Phase 2, adding `channels` table and `sources.channel_id` from Day 1 prevents costly migrations later. When processing YouTube URLs in MVP, we'll automatically extract and store channel metadata. This enables:
- Zero-cost future extensibility (no ALTER TABLE on millions of rows)
- Analytics from Day 1 ("which channels are most popular?")
- Historical data ready when subscriptions launch
- Clean separation between content sources and channel entities

**Trade-off**: Slightly more complex initial schema, but 10x easier Phase 2 implementation.

---

## Development Timeline (Proposed)

### Week 1: Backend Foundation
- [ ] PostgreSQL database setup (Supabase)
- [ ] User authentication (Apple/Google/WeChat OAuth)
- [ ] JWT token management
- [ ] Basic API endpoints (/auth, /users/me)

### Week 2: Content Pipeline
- [ ] YouTube transcript fetcher (youtube-transcript library)
- [ ] Whisper API integration (OpenAI)
- [ ] Claude API integration (Anthropic SDK)
- [ ] BullMQ job queue setup
- [ ] Database storage for sources/insights

### Week 3: iOS MVP
- [ ] Apply Morandi Blue design system
- [ ] HomeView with URL input + Collections
- [ ] Authentication flows (Sign in with Apple, etc.)
- [ ] InsightDetailView with progressive disclosure
- [ ] Favorites with paywall logic

### Week 4: Testing + Polish
- [ ] End-to-end testing (URL → Insight → Favorite)
- [ ] Error handling (invalid URLs, API failures)
- [ ] Loading states and animations
- [ ] TestFlight beta deployment

---

## Next Immediate Steps

1. **Set up backend repository**:
   - Initialize Node.js/TypeScript project
   - Configure Supabase connection
   - Run database migrations

2. **Implement authentication**:
   - Apple Sign In (iOS)
   - Google OAuth
   - WeChat OAuth
   - JWT token generation

3. **Build content pipeline**:
   - YouTube transcript fetcher
   - Claude API integration
   - Job queue for async processing

4. **iOS app development**:
   - Apply design system from samplepages
   - HomeView with URL input
   - Progressive disclosure detail view
   - Authentication integration

---

## Open Questions

1. **Podcast RSS**: How to handle RSS feeds vs direct episode URLs? Need parser.
2. **Sharing**: Web view for shared insights? Require account to view?
3. **Analytics**: Track which insights are most popular? User engagement metrics?
4. **Localization**: English + Chinese? Auto-detect or user preference?

---

## Channel Subscription Feature (Phase 2)

### Overview
Allow users to subscribe to YouTube channels or podcast RSS feeds and receive automatic notifications when new content is published. The database schema is designed from MVP launch to support this feature without migration.

### Implementation Workflows

#### Workflow 1: User Subscribes to a Channel

```typescript
// POST /api/channels/subscribe
async function subscribeToChannel(userId: string, channelUrl: string) {
  // 1. Parse channel information
  const channelInfo = await parseChannelUrl(channelUrl);
  // channelInfo = { platform: 'youtube', channelId: 'UCxxxxxx', name: 'Lex Fridman', ... }

  // 2. Find or create channel record
  let channel = await db.query(
    'SELECT * FROM channels WHERE platform = $1 AND channel_id = $2',
    [channelInfo.platform, channelInfo.channelId]
  );

  if (!channel.rows.length) {
    channel = await db.query(`
      INSERT INTO channels (platform, channel_id, channel_url, channel_name, channel_avatar_url)
      VALUES ($1, $2, $3, $4, $5) RETURNING *
    `, [channelInfo.platform, channelInfo.channelId, channelUrl, channelInfo.name, channelInfo.avatar]);
  }

  // 3. Create subscription relationship
  await db.query(`
    INSERT INTO user_subscriptions (user_id, channel_id, notify_on_new_content)
    VALUES ($1, $2, true) ON CONFLICT DO NOTHING
  `, [userId, channel.rows[0].id]);

  return { success: true, channel: channel.rows[0] };
}
```

#### Workflow 2: Scheduled Channel Monitoring (Cron Job)

```typescript
// Run every hour via cron
async function checkChannelsForNewContent() {
  // 1. Get channels that need checking (based on check_interval_hours)
  const channels = await db.query(`
    SELECT * FROM channels
    WHERE is_active = true
    AND (last_checked_at IS NULL OR last_checked_at < NOW() - INTERVAL '1 hour' * check_interval_hours)
    ORDER BY last_checked_at ASC NULLS FIRST
    LIMIT 50
  `);

  for (const channel of channels.rows) {
    // 2. Fetch latest videos from the channel
    const latestVideos = await fetchChannelVideos(channel.platform, channel.channel_id, { limit: 5 });

    for (const video of latestVideos) {
      // 3. Check if video already exists
      const urlHash = generateUrlHash(video.url);
      const existing = await db.query('SELECT id FROM sources WHERE url_hash = $1', [urlHash]);

      if (existing.rows.length === 0) {
        // 4. New video detected! Store in sources table
        const source = await db.query(`
          INSERT INTO sources (url, url_hash, source_type, title, channel_name, thumbnail_url, channel_id)
          VALUES ($1, $2, $3, $4, $5, $6, $7) RETURNING id
        `, [video.url, urlHash, 'youtube', video.title, channel.channel_name, video.thumbnail, channel.id]);

        // 5. Notify all subscribers of this channel
        const subscribers = await db.query(
          'SELECT user_id FROM user_subscriptions WHERE channel_id = $1 AND notify_on_new_content = true',
          [channel.id]
        );

        for (const sub of subscribers.rows) {
          await db.query(`
            INSERT INTO user_notifications (user_id, source_id, channel_id, notification_type, title, message, thumbnail_url)
            VALUES ($1, $2, $3, 'new_video', $4, $5, $6)
          `, [
            sub.user_id,
            source.rows[0].id,
            channel.id,
            video.title,
            `${channel.channel_name} published a new video`,
            video.thumbnail
          ]);
        }

        // 6. Optional: Auto-generate insights for premium users
        const premiumSubs = await db.query(`
          SELECT us.user_id
          FROM user_subscriptions us
          JOIN users u ON us.user_id = u.id
          WHERE us.channel_id = $1
          AND us.auto_generate_insights = true
          AND u.subscription_tier = 'premium'
        `, [channel.id]);

        if (premiumSubs.rows.length > 0) {
          // Queue insight generation job
          await jobQueue.add('generate-insight', { sourceId: source.rows[0].id });
        }
      }
    }

    // 7. Update channel's last_checked_at timestamp
    await db.query('UPDATE channels SET last_checked_at = NOW() WHERE id = $1', [channel.id]);
  }
}
```

#### Workflow 3: User Views Notifications

```typescript
// GET /api/notifications
async function getUserNotifications(userId: string, unreadOnly: boolean = false) {
  const query = `
    SELECT
      n.id, n.title, n.message, n.thumbnail_url, n.is_read, n.created_at,
      c.channel_name, c.channel_avatar_url,
      s.url as source_url
    FROM user_notifications n
    JOIN channels c ON n.channel_id = c.id
    JOIN sources s ON n.source_id = s.id
    WHERE n.user_id = $1
    ${unreadOnly ? 'AND n.is_read = false' : ''}
    ORDER BY n.created_at DESC
    LIMIT 50
  `;

  const notifications = await db.query(query, [userId]);

  const unreadCount = await db.query(
    'SELECT COUNT(*) FROM user_notifications WHERE user_id = $1 AND is_read = false',
    [userId]
  );

  return {
    notifications: notifications.rows,
    unreadCount: parseInt(unreadCount.rows[0].count)
  };
}

// POST /api/notifications/:id/read
async function markNotificationAsRead(notificationId: string, userId: string) {
  await db.query(
    'UPDATE user_notifications SET is_read = true, read_at = NOW() WHERE id = $1 AND user_id = $2',
    [notificationId, userId]
  );
}
```

### Cost Impact Analysis

**Scenario**: 1,000 active users, each subscribes to 5 channels on average

1. **Channel monitoring costs**:
   - 5,000 unique channels × 1 check/day = 5,000 API calls/day
   - YouTube Data API quota: 10,000 units/day (free tier)
   - Cost: **$0/month** (within free tier)

2. **Auto-insight generation** (optional, premium feature):
   - Assumption: 10% of premium users enable auto-generation
   - 100 premium users × 5 channels × 1 video/week = 500 videos/week = 2,000 videos/month
   - Claude API cost: 2,000 × ($7.50 input + $15 output) / 500 = **$90/month**
   - Offset by premium subscriptions: 100 × $4.99 = **$499/month** → **$409 net profit**

3. **Push notifications**:
   - Apple APNs: Free
   - Firebase Cloud Messaging (Android backup): Free
   - Cost: **$0/month**

**Total incremental cost**: ~$90/month for auto-insights (optional feature)

### Extensibility Benefits

1. **Backward compatible**: MVP sources can later be linked to channels retroactively
2. **Analytics ready**: Can track "most subscribed channels", "trending creators"
3. **Personalization**: User subscription data enables smart recommendations
4. **Content discovery**: "Users who subscribed to X also liked Y"
5. **Monetization**: Premium feature (auto-generate insights for subscriptions)

### Implementation Timeline

**Phase 2 (Post-MVP, Month 2-3)**:
- Week 1: Channel parsing + subscription API
- Week 2: Cron job for monitoring new content
- Week 3: iOS notification UI + badge counts
- Week 4: Push notifications integration (APNs)

**Phase 3 (Month 4-5)**:
- Smart recommendations based on subscription overlap
- "Trending channels" ranking
- Channel analytics dashboard

### Why Design This Now?

Even though subscriptions are not in MVP, the database schema includes `channels` table and `sources.channel_id` from Day 1 because:

1. **Zero migration cost**: Adding the column later requires ALTER TABLE on potentially millions of rows
2. **Data completeness**: Every video processed in MVP will have channel metadata stored
3. **Future-proof**: When we enable subscriptions in Phase 2, historical data is already linked
4. **Analytics readiness**: Can analyze "which channels get processed most" even before subscriptions launch

**MVP Implementation Note**: The `channels` table will be created but may remain empty during MVP. When processing YouTube URLs, we'll extract and store channel info but won't implement subscription logic until Phase 2.

---

## Critical Success Metrics

### MVP Launch (Week 4)
- [ ] User can paste YouTube URL → Get insight in <60 seconds
- [ ] 80%+ use free YouTube subtitles (minimize Whisper costs)
- [ ] Authentication works (Apple/Google/WeChat)
- [ ] Favorites save correctly, paywall triggers at 11th item
- [ ] Featured Collections display pre-processed content

### Post-Launch (Month 1)
- [ ] 100+ sign-ups
- [ ] 500+ insights generated
- [ ] <$100 total infrastructure + API costs
- [ ] 5%+ conversion to paid (5+ paid users)
- [ ] NPS score >40

---

**End of Context File**

*This file should be read at the start of every new Claude session to restore full project context.*
