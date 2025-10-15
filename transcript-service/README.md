# InsightSphere Transcript Service

Fast and reliable Python microservice for YouTube transcript extraction.

## Features

- ⚡ **Ultra-fast**: < 1 second for any video length
- 🌍 **Multi-language**: Automatic language detection and fallback
- 🎯 **Priority-based**: Chinese → English → Other languages
- 🔄 **Auto-fallback**: Manual subtitles → Auto-generated → Any available
- 💰 **Free**: No API costs, no quotas
- 🚀 **RESTful API**: Easy integration with Node.js backend

## Quick Start

### 1. Install Dependencies

```bash
# Create virtual environment (optional but recommended)
python3 -m venv venv
source venv/bin/activate  # On Windows: venv\Scripts\activate

# Install packages
pip install -r requirements.txt
```

### 2. Run the Service

```bash
# Development mode (with auto-reload)
uvicorn main:app --reload --port 8000

# Or use Python directly
python3 main.py
```

### 3. Test the API

```bash
# Health check
curl http://localhost:8000/health

# Get transcript by video ID
curl "http://localhost:8000/transcript/dQw4w9WgXcQ?languages=en"

# Get transcript by full URL
curl "http://localhost:8000/transcript/url/https://www.youtube.com/watch?v=dQw4w9WgXcQ"

# Check available languages
curl http://localhost:8000/available-languages/dQw4w9WgXcQ
```

## API Endpoints

### GET `/health`
Health check endpoint

**Response:**
```json
{
  "status": "healthy",
  "service": "transcript-service",
  "features": {
    "youtube_transcript_api": true,
    "multi_language_support": true,
    "auto_fallback": true
  }
}
```

### GET `/transcript/{video_id}`
Get transcript for a YouTube video

**Parameters:**
- `video_id` (path): YouTube video ID (e.g., `dQw4w9WgXcQ`)
- `languages` (query, optional): Comma-separated language codes (default: `zh,zh-Hans,zh-Hant,en`)

**Response:**
```json
{
  "text": "Full transcript text...",
  "source": "youtube_auto",
  "language": "en",
  "cost": 0.0,
  "duration_seconds": 212,
  "segment_count": 156
}
```

**Error Response (404):**
```json
{
  "detail": {
    "error": "NO_TRANSCRIPT_AVAILABLE",
    "message": "No subtitles or transcripts available for this video",
    "video_id": "xxxxx"
  }
}
```

### GET `/transcript/url/{url}`
Get transcript by full YouTube URL

**Example:**
```
GET /transcript/url/https://www.youtube.com/watch?v=dQw4w9WgXcQ?languages=zh,en
```

### GET `/available-languages/{video_id}`
Get list of available transcript languages

**Response:**
```json
{
  "video_id": "dQw4w9WgXcQ",
  "available_languages": [
    {
      "language": "English",
      "language_code": "en",
      "is_generated": false,
      "is_translatable": true
    },
    {
      "language": "Chinese (Simplified)",
      "language_code": "zh-Hans",
      "is_generated": true,
      "is_translatable": true
    }
  ],
  "count": 2
}
```

## Language Priority

The service tries languages in this order:

1. **Requested languages** (from `languages` parameter)
   - Example: `?languages=zh,en` tries Chinese first, then English

2. **Any available language** (if requested languages not found)
   - Falls back to any subtitle the video has

3. **Error** (if no subtitles at all)
   - Returns 404 with suggestion to use Whisper API

## Integration with Node.js Backend

```typescript
// backend/src/services/transcript.ts
async function getTranscript(youtubeUrl: string): Promise<TranscriptResult> {
  const videoId = extractYouTubeVideoId(youtubeUrl);

  try {
    const response = await fetch(
      `http://localhost:8000/transcript/${videoId}?languages=zh,zh-Hans,en`
    );

    if (!response.ok) {
      const error = await response.json();
      throw new Error(error.detail.message);
    }

    return await response.json();
  } catch (error) {
    console.log('No subtitles found, would use Whisper API');
    throw error;
  }
}
```

## Production Deployment

### Using Docker

```dockerfile
FROM python:3.11-slim

WORKDIR /app

COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

COPY main.py .

EXPOSE 8000

CMD ["uvicorn", "main:app", "--host", "0.0.0.0", "--port", "8000"]
```

### Using systemd (Linux)

```ini
[Unit]
Description=InsightSphere Transcript Service
After=network.target

[Service]
Type=simple
User=www-data
WorkingDirectory=/opt/transcript-service
ExecStart=/opt/transcript-service/venv/bin/uvicorn main:app --host 0.0.0.0 --port 8000
Restart=always

[Install]
WantedBy=multi-user.target
```

## Performance

- **Cold start**: < 500ms
- **Transcript fetch**: < 1 second (any video length)
- **Memory usage**: ~50MB
- **Concurrent requests**: 100+ (with uvicorn workers)

## Troubleshooting

### "No transcript available"
- The video doesn't have subtitles
- Try checking with `/available-languages/{video_id}` first
- Consider using Whisper API as fallback

### "Video unavailable"
- The video might be private, deleted, or region-restricted
- Check if you can access the video manually

### Import errors
- Make sure all dependencies are installed: `pip install -r requirements.txt`
- Use a virtual environment to avoid conflicts

## License

MIT
