# Claude AI 集成完成指南

**目标**：完成 Claude AI 集成，使 iOS 应用显示真实生成的 Insights 而非 mock 数据

**当前状态**：
- ✅ Claude Service 已创建 (`backend/src/services/claudeService.ts`)
- ✅ insights 数据库表已创建
- ✅ ANTHROPIC_API_KEY 已配置
- ❌ 还需集成到后端 API
- ❌ 还需更新 iOS 获取真实数据

---

## 步骤 1: 集成 Claude Service 到后端 API

### 修改文件：`backend/src/index.ts`

#### 1.1 在文件顶部添加 import

```typescript
// 在现有 imports 后添加
import { generateInsightFromTranscript, calculateClaudeCost } from './services/claudeService';
```

#### 1.2 找到 `/api/insights/generate` 路由（大约在第 150-200 行）

**当前代码**（只返回 transcript）：
```typescript
app.post('/api/insights/generate', async (req, res) => {
  try {
    const { url } = req.body;

    // ... 验证 URL ...

    // 获取或创建 source
    const { source, transcript } = await getOrCreateSource(url);

    res.json({
      success: true,
      cached: source.cached,
      sourceId: source.id,
      transcript: {
        length: transcript.length,
        source: transcript.source,
        language: transcript.language,
        cost: transcript.cost
      },
      message: source.cached ? '从缓存获取' : '新生成完成'
    });
  } catch (error) {
    // ... 错误处理 ...
  }
});
```

**修改为**（添加 Claude 生成 insight）：
```typescript
app.post('/api/insights/generate', async (req, res) => {
  try {
    const { url } = req.body;

    console.log(`🚀 Processing video URL: ${url}`);

    if (!url) {
      return res.status(400).json({ error: 'URL is required' });
    }

    // Step 1: 获取或创建 source (transcript)
    const urlHash = crypto.createHash('sha256').update(url).digest('hex');

    // Check if source already exists
    const existingSource = await pool.query(
      'SELECT * FROM sources WHERE url_hash = $1 LIMIT 1',
      [urlHash]
    );

    let source;
    let transcript;
    let transcriptCost = 0;

    if (existingSource.rows.length > 0) {
      console.log('✅ Source already exists (cached)');
      source = existingSource.rows[0];
      transcript = {
        text: source.transcript_text,
        source: source.transcript_source,
        language: source.transcript_language || 'unknown',
        cost: parseFloat(source.whisper_cost_usd) || 0,
      };
    } else {
      console.log('⏳ Fetching transcript from service...');

      // Fetch transcript from Python service
      const { transcript: transcriptData } = await getTranscript(url);

      transcript = transcriptData;
      transcriptCost = transcriptData.cost || 0;

      // Extract video metadata
      const videoId = extractVideoId(url);
      const metadata = await getVideoMetadata(videoId);

      // Insert into sources table
      const insertResult = await pool.query(
        `INSERT INTO sources (url, url_hash, source_type, title, channel_name,
         thumbnail_url, transcript_text, transcript_source, transcript_language, whisper_cost_usd)
         VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9, $10)
         RETURNING *`,
        [
          url,
          urlHash,
          'youtube',
          metadata.title,
          metadata.channelName,
          metadata.thumbnailUrl,
          transcript.text,
          transcript.source,
          transcript.language,
          transcriptCost,
        ]
      );

      source = insertResult.rows[0];
      console.log(`✅ Source created: ${source.id}`);
    }

    // Step 2: Check if insight already exists for this source
    const existingInsight = await pool.query(
      'SELECT * FROM insights WHERE source_id = $1 LIMIT 1',
      [source.id]
    );

    let insight;
    let insightCost = 0;
    let insightCached = false;

    if (existingInsight.rows.length > 0) {
      console.log('✅ Insight already exists (cached)');
      insight = existingInsight.rows[0];
      insightCached = true;
    } else {
      console.log('🤖 Generating insight with Claude AI...');

      const startTime = Date.now();

      // Generate insight using Claude
      const generatedInsight = await generateInsightFromTranscript(
        transcript.text,
        source.title,
        source.channel_name
      );

      const duration = Math.floor((Date.now() - startTime) / 1000);

      // Calculate cost (estimate: ~2000 input tokens, ~1500 output tokens)
      // Actual cost will vary based on transcript length
      const estimatedInputTokens = Math.floor(transcript.text.length / 4);
      const estimatedOutputTokens = 1500;
      insightCost = calculateClaudeCost(estimatedInputTokens, estimatedOutputTokens);

      // Insert into insights table
      const insertInsightResult = await pool.query(
        `INSERT INTO insights (source_id, title, category, tldr, layer2_insights,
         layer3_content, generation_status, generation_cost_usd, generation_duration_seconds)
         VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9)
         RETURNING *`,
        [
          source.id,
          generatedInsight.title,
          generatedInsight.category || 'General',
          generatedInsight.tldr,
          JSON.stringify(generatedInsight.layer2_insights),
          JSON.stringify(generatedInsight.layer3_content),
          'completed',
          insightCost,
          duration,
        ]
      );

      insight = insertInsightResult.rows[0];
      console.log(`✅ Insight generated and stored: ${insight.id} (${duration}s, $${insightCost.toFixed(4)})`);
    }

    // Step 3: Return complete response
    res.json({
      success: true,
      cached: insightCached,
      sourceId: source.id,
      insightId: insight.id,

      // Transcript info
      transcript: {
        length: transcript.text.length,
        source: transcript.source,
        language: transcript.language,
        cost: transcriptCost,
      },

      // Insight data (NEW!)
      insight: {
        title: insight.title,
        category: insight.category,
        tldr: insight.tldr,
        layer2_insights: insight.layer2_insights,
        layer3_content: insight.layer3_content,
        generationCost: parseFloat(insight.generation_cost_usd),
      },

      message: insightCached ? '从缓存获取' : '新生成完成',
    });

  } catch (error) {
    console.error('❌ End-to-end processing failed:', error);
    res.status(500).json({
      error: 'Failed to generate insight',
      message: error instanceof Error ? error.message : 'Unknown error',
    });
  }
});
```

#### 1.3 添加辅助函数（如果还没有）

在 `/api/insights/generate` 路由之前添加：

```typescript
// Helper: Extract YouTube video ID
function extractVideoId(url: string): string {
  const patterns = [
    /(?:youtube\.com\/watch\?v=|youtu\.be\/)([^&\n?#]+)/,
    /youtube\.com\/embed\/([^&\n?#]+)/,
  ];

  for (const pattern of patterns) {
    const match = url.match(pattern);
    if (match) return match[1];
  }

  throw new Error('Invalid YouTube URL');
}

// Helper: Get video metadata (placeholder - can enhance later)
async function getVideoMetadata(videoId: string) {
  // For now, return placeholder metadata
  // TODO: Use YouTube Data API to fetch real metadata
  return {
    title: 'Video Title',
    channelName: 'Channel Name',
    thumbnailUrl: `https://img.youtube.com/vi/${videoId}/maxresdefault.jpg`,
  };
}
```

---

## 步骤 2: 更新 iOS 数据模型

### 修改文件：`XCode/InsightSphere/InsightSphere/Models/APIModels.swift`

#### 2.1 更新 `InsightGenerationResponse` 结构

**当前代码**：
```swift
struct InsightGenerationResponse: Codable {
    let success: Bool
    let cached: Bool
    let sourceId: String
    let transcript: TranscriptInfo
    let message: String?
}
```

**修改为**（添加 insight 字段）：
```swift
struct InsightGenerationResponse: Codable {
    let success: Bool
    let cached: Bool
    let sourceId: String
    let insightId: String       // 新增
    let transcript: TranscriptInfo
    let insight: InsightData    // 新增
    let message: String?

    enum CodingKeys: String, CodingKey {
        case success
        case cached
        case sourceId
        case insightId
        case transcript
        case insight
        case message
    }
}

// 新增：Insight 数据结构
struct InsightData: Codable {
    let title: String
    let category: String
    let tldr: String
    let layer2Insights: [Layer2Insight]
    let layer3Content: Layer3Content
    let generationCost: Double

    enum CodingKeys: String, CodingKey {
        case title
        case category
        case tldr
        case layer2Insights = "layer2_insights"
        case layer3Content = "layer3_content"
        case generationCost
    }
}

struct Layer2Insight: Codable, Identifiable {
    let id = UUID()
    let icon: String
    let title: String
    let content: String

    enum CodingKeys: String, CodingKey {
        case icon
        case title
        case content
    }
}

struct Layer3Content: Codable {
    let sections: [Layer3Section]
}

struct Layer3Section: Codable, Identifiable {
    let id = UUID()
    let title: String
    let content: String

    enum CodingKeys: String, CodingKey {
        case title
        case content
    }
}
```

---

## 步骤 3: 更新 HomeView 使用真实数据

### 修改文件：`XCode/InsightSphere/InsightSphere/Views/HomeView.swift`

#### 3.1 找到 "洞见细节 Dive Deep" 按钮（大约在第 326 行）

**当前代码**（使用 mock 数据）：
```swift
// Dive Deep Button
NavigationLink(destination: InsightDetailView(insight: .mockInsight)) {
    // ...
}
```

**修改为**（使用真实数据）：
```swift
// Dive Deep Button
NavigationLink(destination: InsightDetailView(insight: convertToInsight(result))) {
    HStack {
        Image(systemName: "arrow.down.circle.fill")
            .font(.system(size: 18))

        Text("洞见细节")
            .font(.system(size: 16, weight: .semibold))

        Text("Dive Deep")
            .font(.system(size: 14))
            .opacity(0.7)

        Spacer()

        Image(systemName: "chevron.right")
            .font(.system(size: 14, weight: .semibold))
    }
    .foregroundColor(.white)
    .padding()
    .background(AppColors.primary)
    .cornerRadius(12)
}
```

#### 3.2 添加转换函数（在 HomeView 的底部，其他 helper functions 附近）

```swift
// MARK: - Helper: Convert API Response to Insight Model

private func convertToInsight(_ response: InsightGenerationResponse) -> Insight {
    // Convert Layer2 insights
    let layer2 = response.insight.layer2Insights.map { apiInsight in
        CoreInsight(
            icon: apiInsight.icon,
            title: apiInsight.title,
            content: apiInsight.content
        )
    }

    // Convert Layer3 content
    let layer3 = DeepDive(
        sections: response.insight.layer3Content.sections.map { apiSection in
            DeepDiveSection(
                title: apiSection.title,
                content: apiSection.content
            )
        }
    )

    // Create metadata (from source info if available)
    let metadata = InsightMetadata(
        author: nil,
        publishDate: nil,
        readTime: estimateReadTime(response.insight.layer3Content),
        category: response.insight.category,
        sourceType: "youtube",
        sourceUrl: urlInput,
        thumbnailUrl: nil,
        channelName: nil
    )

    return Insight(
        id: response.insightId,
        sourceId: response.sourceId,
        title: response.insight.title,
        tldr: response.insight.tldr,
        layer2Insights: layer2,
        layer3Content: layer3,
        metadata: metadata,
        createdAt: ISO8601DateFormatter().string(from: Date())
    )
}

// Estimate read time based on word count
private func estimateReadTime(_ layer3: Layer3Content) -> Int {
    let totalWords = layer3.sections.reduce(0) { count, section in
        count + section.content.split(separator: " ").count
    }
    return max(1, totalWords / 200) // 200 words per minute
}
```

---

## 步骤 4: 测试完整流程

### 4.1 重启后端服务

```bash
cd /Users/yululiu/Documents/InsightSphere/backend
npm run dev
```

### 4.2 测试 API（使用 curl）

```bash
curl -X POST http://localhost:3000/api/insights/generate \
  -H "Content-Type: application/json" \
  -d '{"url":"https://www.youtube.com/watch?v=aircAruvnKk"}' \
  | python3 -m json.tool
```

**预期结果**：
- ✅ 返回包含 `insight` 对象
- ✅ `insight.title`, `insight.tldr`, `insight.layer2_insights` 都有值
- ✅ 第一次调用会较慢（3-10秒，因为调用 Claude）
- ✅ 第二次调用会很快（1-2秒，从缓存）

### 4.3 在 iOS 中测试

1. 在 Xcode 中 **Clean + Build**：
   - `Cmd + Shift + K` (Clean)
   - `Cmd + B` (Build)
   - `Cmd + R` (Run)

2. 在应用中输入 URL：
   ```
   https://www.youtube.com/watch?v=aircAruvnKk
   ```

3. 点击 "Generate Insights"

4. **预期结果**：
   - ✅ 智能进度显示（检测到字幕）
   - ✅ 处理完成后显示 result card
   - ✅ 点击 "洞见细节 Dive Deep"
   - ✅ 跳转到 InsightDetailView，显示**真实的 Claude 生成内容**！

---

## 步骤 5: 调试常见问题

### 问题 1: Claude API 错误

**症状**：后端报错 "Claude insight generation failed"

**解决**：
1. 检查 `.env` 中的 `ANTHROPIC_API_KEY` 是否正确
2. 检查 API key 是否有足够的 credits
3. 查看后端日志中的详细错误信息

### 问题 2: JSON 解析错误

**症状**：iOS 报错 "decodingError"

**解决**：
1. 在后端添加日志，打印 Claude 返回的原始 JSON
2. 检查 `layer2_insights` 和 `layer3_content` 的结构是否匹配
3. 确保 Claude 返回的是有效的 JSON

### 问题 3: iOS 仍显示 mock 数据

**症状**：InsightDetailView 显示 "AI's Impact on Modern Product Design"（mock 数据）

**解决**：
1. 确认已执行 `convertToInsight()` 函数
2. 检查 `NavigationLink` 是否使用 `convertToInsight(result)`
3. Clean Build Folder (`Cmd + Shift + K`)

---

## 完成后的完整流程

```
用户输入 YouTube URL
    ↓
[iOS] HomeView - generateInsight()
    ↓
[Backend] POST /api/insights/generate
    ↓
[Backend] 获取 Transcript (YouTube 字幕 or Whisper)
    ↓
[Backend] 调用 Claude AI 生成 Insight
    ↓
[Backend] 存储到 insights 表
    ↓
[Backend] 返回完整 JSON (transcript + insight)
    ↓
[iOS] 解析 API 响应
    ↓
[iOS] convertToInsight() 转换为 Insight 模型
    ↓
[iOS] 点击 "洞见细节 Dive Deep"
    ↓
[iOS] InsightDetailView 显示真实的 3层内容！
```

---

## 预估成本

### 每次生成 Insight 的成本：

- **有字幕视频**：
  - Transcript: $0 (免费)
  - Claude: ~$0.02-0.05
  - **总计**: ~$0.03

- **无字幕视频**（30分钟）：
  - Whisper: $0.18
  - Claude: ~$0.02-0.05
  - **总计**: ~$0.20-0.23

### 月度成本预估（500个视频）：

- 80% 有字幕：400 × $0.03 = **$12**
- 20% 无字幕：100 × $0.22 = **$22**
- **月总计**: **~$34** (Claude + Whisper)

---

## 下一步优化（可选）

1. **添加进度回调**：让 Claude 生成时实时更新 iOS 进度
2. **异步处理**：对于长视频，返回 job ID，后台处理
3. **缓存优化**：预先生成热门视频的 insights
4. **错误重试**：Claude API 失败时自动重试
5. **质量检查**：验证生成的 insights 是否符合质量标准

---

## 文件清单

需要修改的文件：
- ✅ `backend/src/services/claudeService.ts` (已创建)
- ✅ `backend/migrations/003_create_insights_table.sql` (已创建)
- ❌ `backend/src/index.ts` (需修改)
- ❌ `XCode/InsightSphere/InsightSphere/Models/APIModels.swift` (需修改)
- ❌ `XCode/InsightSphere/InsightSphere/Views/HomeView.swift` (需修改)

---

**祝你集成顺利！有任何问题随时问我。** 🚀
