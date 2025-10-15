# InsightSphere - 端到端测试指南

## 🎯 测试流程

```
视频URL
   ↓
Transcript Service (Python - Port 8000)
   ↓
Backend API (TypeScript - Port 3000)
   ↓
PostgreSQL Database
   ↓
iOS App / Web Frontend
```

---

## ✅ 当前状态

### 1. Transcript Service (Python)
- **状态**: ✅ 运行中
- **端口**: 8000
- **URL**: http://localhost:8000
- **功能**:
  - Method 1: youtube-transcript-api
  - Method 3: Whisper API
  - Method 4: Azure Speech (已配置)
  - URL Hash缓存
  - Hallucination清理

### 2. Backend API (TypeScript/Node.js)
- **状态**: ✅ 运行中
- **端口**: 3000
- **URL**: http://localhost:3000
- **数据库**: ✅ PostgreSQL连接成功
- **功能**:
  - 用户认证
  - Transcript存储
  - API endpoints

---

## 🧪 完整端到端测试

### 测试1: 直接测试Transcript Service

```bash
# 测试刚才成功的视频 (39分钟)
curl -s "http://localhost:8000/transcript/jMfuV-m-R_w?languages=zh,en" | jq '{
  source,
  method,
  duration_minutes: (.duration_seconds / 60),
  cost,
  text_length: (.text | length),
  from_cache: false
}'

# 再次请求（应该从缓存返回）
curl -s "http://localhost:8000/transcript/jMfuV-m-R_w?languages=zh,en" | jq '{
  source,
  method,
  text_length: (.text | length),
  from_cache: true
}'
```

**预期结果**:
```json
{
  "source": "whisper",
  "method": "whisper",
  "duration_minutes": 39.32,
  "cost": 0.236,
  "text_length": 13056
}
```

### 测试2: Backend API调用Transcript Service

Backend需要更新transcriptService.ts来调用新的Python服务。

**当前Backend配置** (需要更新):
- 使用旧的yt-dlp方法
- 30秒timeout（对Whisper来说太短）

**更新后的配置**:
```typescript
// src/services/transcriptService.ts
const TRANSCRIPT_SERVICE_URL = 'http://localhost:8000';

async function getTranscript(videoUrl: string) {
  const response = await axios.get(
    `${TRANSCRIPT_SERVICE_URL}/transcript/url/${encodeURIComponent(videoUrl)}`,
    {
      params: {
        languages: 'zh,zh-Hans,zh-Hant,en',
        enable_whisper: true,
        use_cache: true
      },
      timeout: 300000  // 5分钟（足够Whisper处理）
    }
  );

  return response.data;
}
```

### 测试3: 完整流程 (Video → Transcript → Database)

```bash
# 1. 调用Backend API
curl -X POST http://localhost:3000/api/insights/generate \
  -H "Content-Type: application/json" \
  -d '{
    "url": "https://www.youtube.com/watch?v=jMfuV-m-R_w"
  }' | jq '.'

# 2. 检查数据库中的记录
# (需要Backend实现插入逻辑)
```

---

## 📊 数据库Schema

根据CLAUDE.md，需要以下表：

```sql
-- Sources表 (存储视频元数据和transcript)
CREATE TABLE sources (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  url TEXT UNIQUE NOT NULL,
  url_hash TEXT UNIQUE NOT NULL,
  source_type VARCHAR(20) NOT NULL,  -- 'youtube' | 'podcast'
  title TEXT,
  channel_name TEXT,
  duration_seconds INT,
  thumbnail_url TEXT,
  transcript_text TEXT NOT NULL,
  transcript_source VARCHAR(20),  -- 'youtube_manual' | 'youtube_auto' | 'whisper' | 'azure_speech'
  whisper_cost_usd DECIMAL(10,4) DEFAULT 0,
  processed_at TIMESTAMP DEFAULT NOW(),
  created_at TIMESTAMP DEFAULT NOW()
);

-- Insights表 (存储生成的insights)
CREATE TABLE insights (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  source_id UUID NOT NULL REFERENCES sources(id) ON DELETE CASCADE,
  title TEXT NOT NULL,
  tldr TEXT NOT NULL,
  layer2_insights JSONB NOT NULL,
  layer3_content JSONB NOT NULL,
  generation_status VARCHAR(20) DEFAULT 'completed',
  generation_cost_usd DECIMAL(10,4) DEFAULT 0,
  created_at TIMESTAMP DEFAULT NOW(),
  UNIQUE(source_id)
);
```

---

## 🔧 需要的Backend更新

### 1. 更新transcriptService.ts

```typescript
import axios from 'axios';

const TRANSCRIPT_SERVICE_URL = process.env.TRANSCRIPT_SERVICE_URL || 'http://localhost:8000';

export interface TranscriptResult {
  text: string;
  source: 'youtube_manual' | 'youtube_auto' | 'whisper' | 'azure_speech';
  language: string;
  cost: number;
  duration_seconds: number;
  segment_count: number;
  method: string;
  processing_time: number;
}

export async function getTranscript(videoUrl: string): Promise<TranscriptResult> {
  try {
    const response = await axios.get(
      `${TRANSCRIPT_SERVICE_URL}/transcript/url/${encodeURIComponent(videoUrl)}`,
      {
        params: {
          languages: 'zh,zh-Hans,zh-Hant,en',
          enable_whisper: true,
          use_cache: true
        },
        timeout: 300000  // 5分钟
      }
    );

    return response.data;
  } catch (error) {
    if (axios.isAxiosError(error)) {
      throw new Error(`Transcript service error: ${error.message}`);
    }
    throw error;
  }
}
```

### 2. 创建Source存储Service

```typescript
// src/services/sourceService.ts
import { pool } from '../db';
import crypto from 'crypto';

export function generateUrlHash(url: string): string {
  const normalized = url.toLowerCase().trim();
  return crypto.createHash('sha256').update(normalized).digest('hex');
}

export async function storeSource(data: {
  url: string;
  transcriptText: string;
  source: string;
  durationSeconds: number;
  cost: number;
}) {
  const urlHash = generateUrlHash(data.url);

  const result = await pool.query(
    `INSERT INTO sources (
      url, url_hash, source_type, transcript_text,
      transcript_source, whisper_cost_usd, duration_seconds
    ) VALUES ($1, $2, $3, $4, $5, $6, $7)
    ON CONFLICT (url_hash) DO UPDATE SET
      transcript_text = EXCLUDED.transcript_text,
      processed_at = NOW()
    RETURNING id`,
    [
      data.url,
      urlHash,
      'youtube',
      data.transcriptText,
      data.source,
      data.cost,
      data.durationSeconds
    ]
  );

  return result.rows[0];
}
```

### 3. 创建端到端API Endpoint

```typescript
// src/routes/insights.ts
router.post('/generate', async (req, res) => {
  const { url } = req.body;

  try {
    // 1. 获取transcript
    const transcript = await getTranscript(url);

    // 2. 存储到数据库
    const source = await storeSource({
      url,
      transcriptText: transcript.text,
      source: transcript.source,
      durationSeconds: transcript.duration_seconds,
      cost: transcript.cost
    });

    // 3. 返回结果
    res.json({
      success: true,
      sourceId: source.id,
      transcript: {
        length: transcript.text.length,
        source: transcript.source,
        cost: transcript.cost
      }
    });
  } catch (error) {
    res.status(500).json({
      success: false,
      error: error.message
    });
  }
});
```

---

## 🚀 立即可测试的流程

### 当前可用（无需修改Backend）:

```bash
# 步骤1: 测试Transcript Service
curl -s "http://localhost:8000/transcript/jMfuV-m-R_w" | jq '{
  source,
  cost,
  duration_minutes: (.duration_seconds/60),
  text_length: (.text|length)
}'

# 步骤2: 查看缓存
curl -s "http://localhost:8000/cache/stats" | jq '.'

# 步骤3: 测试第二次请求（instant from cache）
time curl -s "http://localhost:8000/transcript/jMfuV-m-R_w" > /dev/null
```

### 需要Backend更新后:

```bash
# 完整端到端测试
curl -X POST http://localhost:3000/api/insights/generate \
  -H "Content-Type: application/json" \
  -d '{"url": "https://www.youtube.com/watch?v=jMfuV-m-R_w"}' | jq '.'

# 检查数据库
psql -d insightsphere -c "SELECT url, transcript_source, duration_seconds, whisper_cost_usd FROM sources ORDER BY created_at DESC LIMIT 5;"
```

---

## 📝 总结

### ✅ 已完成
1. Transcript Service完全可用 (Port 8000)
2. Backend API运行中 (Port 3000)
3. 数据库连接成功
4. 缓存系统工作正常

### 🔄 需要更新（10分钟工作）
1. Backend的transcriptService.ts - 调用新的Python服务
2. Backend的sourceService.ts - 存储transcript到数据库
3. Backend的insights route - 端到端API endpoint

### 🎯 更新后可实现
```
iOS App
  ↓ POST /api/insights/generate
Backend (检查缓存 → 调用Transcript Service)
  ↓
Transcript Service (智能路由: Method 1→3→4)
  ↓ 返回transcript
Backend (存储到PostgreSQL)
  ↓ 返回结果
iOS App (显示进度/结果)
```

---

**要我帮你实施Backend的更新吗？这样就可以完整测试整个流程了！**
