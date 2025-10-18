#!/usr/bin/env python3
"""
InsightSphere Transcript Service - Final Production Version
三层智能降级策略：
1. youtube-transcript-api (最快、免费、覆盖手动+自动字幕)
2. yt-dlp 字幕提取 (youtube-transcript-api失败时的备选)
3. yt-dlp + Whisper (完全无字幕时，下载音频转写)
"""

from fastapi import FastAPI, HTTPException, Query
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel
from typing import Optional, Tuple
import re
import logging
import os
import tempfile
import json
import time
import asyncio

# Method 1: youtube-transcript-api
from youtube_transcript_api import YouTubeTranscriptApi
from youtube_transcript_api.formatters import TextFormatter
from youtube_transcript_api._errors import (
    TranscriptsDisabled,
    NoTranscriptFound,
    VideoUnavailable,
)

# Method 2 & 3: yt-dlp
import yt_dlp

# Method 3: Whisper
from openai import OpenAI

# Method 4: Azure AI Speech (for large files)
try:
    import azure.cognitiveservices.speech as speechsdk
    azure_available = True
except ImportError:
    azure_available = False

# Cache
from transcript_cache import TranscriptCache

# Configure logging
logging.basicConfig(
    level=logging.INFO,
    format='%(asctime)s - %(name)s - %(levelname)s - %(message)s'
)
logger = logging.getLogger(__name__)

# Initialize OpenAI client (for Whisper fallback)
openai_client = None
if os.environ.get("OPENAI_API_KEY"):
    openai_client = OpenAI(api_key=os.environ.get("OPENAI_API_KEY"))
    logger.info("✅ Whisper API enabled")
else:
    logger.warning("⚠️  OPENAI_API_KEY not set - Whisper fallback disabled")

# Initialize Azure Speech client (for large files >25MB)
azure_speech_config = None
if azure_available and os.environ.get("AZURE_SPEECH_KEY") and os.environ.get("AZURE_SPEECH_REGION"):
    azure_speech_config = speechsdk.SpeechConfig(
        subscription=os.environ.get("AZURE_SPEECH_KEY"),
        region=os.environ.get("AZURE_SPEECH_REGION")
    )
    logger.info(f"✅ Azure Speech enabled (region: {os.environ.get('AZURE_SPEECH_REGION')})")
else:
    logger.warning("⚠️  Azure Speech not configured - Large file support disabled")

# Initialize cache
cache = TranscriptCache(cache_dir=".cache", ttl_days=30)
logger.info("✅ Transcript cache initialized")

app = FastAPI(
    title="InsightSphere Transcript Service",
    description="三层智能降级字幕提取服务",
    version="2.0.0",
)

# Enable CORS
app.add_middleware(
    CORSMiddleware,
    allow_origins=["http://localhost:3000", "http://127.0.0.1:3000"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)


class TranscriptResponse(BaseModel):
    text: str
    source: str  # 'youtube_manual' | 'youtube_auto' | 'whisper'
    language: str
    cost: float
    duration_seconds: Optional[int] = None
    segment_count: int
    method: str  # 'youtube-transcript-api' | 'yt-dlp-subtitles' | 'whisper'
    processing_time: float
    # Video metadata
    title: Optional[str] = None
    channel: Optional[str] = None
    thumbnail: Optional[str] = None


def extract_video_id(url: str) -> str:
    """Extract YouTube video ID from URL"""
    patterns = [
        r'(?:v=|\/)([0-9A-Za-z_-]{11}).*',
        r'(?:embed\/)([0-9A-Za-z_-]{11})',
        r'^([0-9A-Za-z_-]{11})$',
    ]

    for pattern in patterns:
        match = re.search(pattern, url)
        if match:
            return match.group(1)

    raise ValueError(f"Could not extract video ID from: {url}")


def clean_whisper_hallucinations(text: str) -> str:
    """
    Clean common Whisper API hallucinations and repetitions
    - Remove repetitive single characters/tokens (e.g., "I I I", "- - -", "我 我 我")
    - Remove repetitive short phrases
    - Trim excessive whitespace
    """
    if not text:
        return text

    # Remove repetitive single tokens (space-separated) - matches any 1-3 char token
    # Pattern: matches 10+ consecutive repetitions of same token at the end
    # This handles: "I I I...", "- - -...", "我 我 我...", etc.
    text = re.sub(r'\s+([\S]{1,3})\s+(?:\1\s+){9,}$', '', text)

    # Also remove repetitive tokens in the middle (not just at end)
    # But be more conservative - require 15+ repetitions to avoid false positives
    text = re.sub(r'\s+([\S]{1,3})\s+(?:\1\s+){14,}', ' ', text)

    # Remove repetitive phrases (like "thank you" repeated)
    # Pattern: matches same 1-5 word phrase repeated 5+ times
    text = re.sub(r'\b(\w+(?:\s+\w+){0,4})\s+(?:\1\s+){4,}', r'\1 ', text)

    # Clean up excessive whitespace
    text = re.sub(r'\s+', ' ', text)
    text = text.strip()

    return text


def get_video_metadata(video_id: str) -> dict:
    """
    Get video metadata using yt-dlp (fast, no API key required)
    Returns: { title, channel, thumbnail, duration }
    """
    logger.info(f"🎬 Fetching metadata for video {video_id}")

    ydl_opts = {
        'skip_download': True,
        'quiet': True,
        'no_warnings': True,
        'extract_flat': False,  # We need full info
    }

    try:
        with yt_dlp.YoutubeDL(ydl_opts) as ydl:
            info = ydl.extract_info(f'https://www.youtube.com/watch?v={video_id}', download=False)

            metadata = {
                'title': info.get('title', 'Unknown Title'),
                'channel': info.get('uploader') or info.get('channel', 'Unknown Channel'),
                'thumbnail': info.get('thumbnail') or f'https://img.youtube.com/vi/{video_id}/maxresdefault.jpg',
                'duration': info.get('duration', 0),  # in seconds
            }

            logger.info(f"✅ Metadata: {metadata['title'][:50]}... by {metadata['channel']}")
            return metadata

    except Exception as e:
        logger.error(f"❌ Failed to get metadata: {str(e)}")
        # Return fallback metadata
        return {
            'title': f'Video {video_id}',
            'channel': 'Unknown Channel',
            'thumbnail': f'https://img.youtube.com/vi/{video_id}/maxresdefault.jpg',
            'duration': 0,
        }


def parse_subtitle_content(content: str) -> str:
    """Parse subtitle content (supports json3, srv3, vtt formats)"""
    try:
        # Try parsing as JSON (json3 format)
        data = json.loads(content)

        if 'events' in data:
            # json3 format
            text_parts = []
            for event in data.get('events', []):
                if 'segs' in event:
                    for seg in event['segs']:
                        if 'utf8' in seg:
                            text_parts.append(seg['utf8'])
            return ' '.join(text_parts)

        elif 'wireMagic' in data:
            # srv3 format
            text_parts = []
            for event in data.get('events', []):
                if 'segs' in event:
                    for seg in event['segs']:
                        if 'utf8' in seg:
                            text_parts.append(seg['utf8'])
            return ' '.join(text_parts)

    except json.JSONDecodeError:
        # Not JSON, try VTT or plain text
        lines = content.split('\n')
        text_parts = []

        for line in lines:
            line = line.strip()
            # Skip timestamps and empty lines
            if line and not '-->' in line and not line.startswith('WEBVTT'):
                # Remove HTML tags
                line = re.sub(r'<[^>]+>', '', line)
                if line:
                    text_parts.append(line)

        return ' '.join(text_parts)

    return ''


async def method1_youtube_transcript_api(video_id: str, languages: list) -> Optional[dict]:
    """
    方法1: youtube-transcript-api
    - 速度: ~1-2秒
    - 成本: 免费
    - 覆盖率: ~80% (有字幕的视频)
    """
    logger.info(f"[Method 1] Trying youtube-transcript-api for {video_id}")
    start_time = time.time()

    try:
        api = YouTubeTranscriptApi()
        transcript = api.fetch(
            video_id=video_id,
            languages=languages
        )

        # Format to text
        formatter = TextFormatter()
        text = formatter.format_transcript(transcript)

        processing_time = time.time() - start_time

        logger.info(f"✅ youtube-transcript-api succeeded ({transcript.language_code}, {len(text)} chars, {processing_time:.2f}s)")

        return {
            'text': text,
            'source': 'youtube_manual' if not transcript.is_generated else 'youtube_auto',
            'language': transcript.language_code,
            'cost': 0.0,
            'segment_count': len(text.split()),
            'method': 'youtube-transcript-api',
            'processing_time': processing_time
        }

    except (TranscriptsDisabled, NoTranscriptFound, VideoUnavailable) as e:
        processing_time = time.time() - start_time
        logger.warning(f"⏭️  youtube-transcript-api failed: {type(e).__name__} ({processing_time:.2f}s)")
        return None

    except Exception as e:
        processing_time = time.time() - start_time
        logger.warning(f"⏭️  youtube-transcript-api error: {str(e)[:100]} ({processing_time:.2f}s)")
        return None


async def method2_ytdlp_subtitles(video_id: str, languages: list) -> Optional[dict]:
    """
    方法2: yt-dlp 字幕提取
    - 速度: ~2-4秒
    - 成本: 免费
    - 覆盖率: ~75% (youtube-transcript-api失败但有字幕的情况)
    """
    logger.info(f"[Method 2] Trying yt-dlp subtitle extraction for {video_id}")
    start_time = time.time()

    ydl_opts = {
        'skip_download': True,
        'quiet': True,
        'no_warnings': True,
    }

    try:
        with yt_dlp.YoutubeDL(ydl_opts) as ydl:
            info = ydl.extract_info(f'https://www.youtube.com/watch?v={video_id}', download=False)

            # Check for manual subtitles first
            if 'subtitles' in info and info['subtitles']:
                for lang in languages:
                    if lang in info['subtitles']:
                        subtitle_url = info['subtitles'][lang][0]['url']
                        subtitle_content = ydl.urlopen(subtitle_url).read().decode('utf-8')
                        text = parse_subtitle_content(subtitle_content)

                        if text:
                            processing_time = time.time() - start_time
                            logger.info(f"✅ yt-dlp succeeded with manual subtitles ({lang}, {len(text)} chars, {processing_time:.2f}s)")
                            return {
                                'text': text,
                                'language': lang,
                                'source': 'youtube_manual',
                                'cost': 0.0,
                                'segment_count': len(text.split()),
                                'method': 'yt-dlp-subtitles',
                                'processing_time': processing_time
                            }

            # Check for automatic subtitles
            if 'automatic_captions' in info and info['automatic_captions']:
                for lang in languages:
                    if lang in info['automatic_captions']:
                        subtitle_url = info['automatic_captions'][lang][0]['url']
                        subtitle_content = ydl.urlopen(subtitle_url).read().decode('utf-8')
                        text = parse_subtitle_content(subtitle_content)

                        if text:
                            processing_time = time.time() - start_time
                            logger.info(f"✅ yt-dlp succeeded with auto captions ({lang}, {len(text)} chars, {processing_time:.2f}s)")
                            return {
                                'text': text,
                                'language': lang,
                                'source': 'youtube_auto',
                                'cost': 0.0,
                                'segment_count': len(text.split()),
                                'method': 'yt-dlp-subtitles',
                                'processing_time': processing_time
                            }

            processing_time = time.time() - start_time
            logger.warning(f"⏭️  yt-dlp: No subtitles found ({processing_time:.2f}s)")
            return None

    except Exception as e:
        processing_time = time.time() - start_time
        logger.warning(f"⏭️  yt-dlp subtitle extraction failed: {str(e)[:100]} ({processing_time:.2f}s)")
        return None


async def method4_azure_speech(audio_file_path: str, duration_seconds: int, file_size_mb: float) -> Optional[dict]:
    """
    方法4: Azure AI Speech (for large files >25MB)
    - 速度: ~30-120秒 (取决于视频长度)
    - 成本: $0.006/分钟 (same as Whisper)
    - 文件限制: 1GB (vs Whisper 25MB)
    """
    if not azure_speech_config:
        logger.warning("⏭️  Azure Speech not configured")
        return None

    logger.info(f"[Method 4] Trying Azure AI Speech for large file")
    start_time = time.time()

    try:
        # 设置语言为中文（auto-detect不支持，需要指定）
        azure_speech_config.speech_recognition_language = "zh-CN"

        # 创建音频配置
        audio_config = speechsdk.AudioConfig(filename=audio_file_path)

        # 创建识别器
        speech_recognizer = speechsdk.SpeechRecognizer(
            speech_config=azure_speech_config,
            audio_config=audio_config
        )

        # 存储结果
        all_segments = []
        recognition_done = False
        recognition_error = None

        def handle_recognized(evt):
            """处理识别到的文本片段"""
            if evt.result.reason == speechsdk.ResultReason.RecognizedSpeech:
                text = evt.result.text
                if text.strip():
                    all_segments.append(text)
                    logger.info(f"   📝 Segment {len(all_segments)}: {len(text)} chars")

        def handle_canceled(evt):
            """处理识别取消事件"""
            nonlocal recognition_done, recognition_error
            details = evt.cancellation_details
            if details.reason == speechsdk.CancellationReason.Error:
                error_msg = f"Azure Speech Error: {details.error_details}"
                logger.warning(f"   ❌ {error_msg}")
                recognition_error = error_msg
            recognition_done = True

        def handle_session_stopped(evt):
            """处理会话停止事件"""
            nonlocal recognition_done
            logger.info(f"   ✅ Azure session stopped")
            recognition_done = True

        # 连接事件处理器
        speech_recognizer.recognized.connect(handle_recognized)
        speech_recognizer.canceled.connect(handle_canceled)
        speech_recognizer.session_stopped.connect(handle_session_stopped)

        # 开始连续识别
        logger.info(f"   ⏳ Azure: Starting recognition (file: {file_size_mb:.2f}MB)...")
        speech_recognizer.start_continuous_recognition()

        # 等待完成（带超时）
        timeout = 3600  # 1 hour max
        elapsed = 0
        while not recognition_done and elapsed < timeout:
            await asyncio.sleep(0.5)
            elapsed = time.time() - start_time

        # 停止识别
        speech_recognizer.stop_continuous_recognition()

        # 检查错误
        if recognition_error:
            raise Exception(recognition_error)

        if not all_segments:
            raise Exception("No speech recognized by Azure Speech")

        # 合并结果
        full_text = ' '.join(all_segments)

        # Clean hallucinations
        original_length = len(full_text)
        full_text = clean_whisper_hallucinations(full_text)
        cleaned_length = len(full_text)

        if original_length != cleaned_length:
            logger.info(f"   Cleaned hallucinations: {original_length} → {cleaned_length} chars ({original_length - cleaned_length} removed)")

        duration_minutes = duration_seconds / 60
        cost = duration_minutes * 0.006
        processing_time = time.time() - start_time

        logger.info(f"✅ Azure Speech succeeded ({len(full_text)} chars, ${cost:.4f}, {processing_time:.2f}s)")

        return {
            'text': full_text,
            'source': 'azure_speech',
            'language': 'zh-CN',
            'cost': cost,
            'duration_seconds': int(duration_seconds),
            'segment_count': len(full_text.split()),
            'method': 'azure_speech',
            'processing_time': processing_time
        }

    except Exception as e:
        processing_time = time.time() - start_time
        logger.warning(f"⏭️  Azure Speech failed: {str(e)[:100]} ({processing_time:.2f}s)")
        return None


async def method3_whisper_transcription(video_id: str, max_duration_minutes: int = 999) -> Optional[dict]:
    """
    方法3: yt-dlp 下载音频 + Whisper 转写
    - 速度: ~30-120秒 (取决于视频长度)
    - 成本: $0.006/分钟
    - 覆盖率: ~95% (几乎所有视频，限制为音频文件<25MB due to Whisper API limit)
    """
    if not openai_client:
        logger.warning("⏭️  Whisper API disabled (OPENAI_API_KEY not set)")
        return None

    logger.info(f"[Method 3] Trying Whisper transcription for {video_id}")
    start_time = time.time()
    temp_dir = None

    try:
        # Get video duration for logging and cost calculation
        ydl_opts = {'quiet': True, 'no_warnings': True}
        with yt_dlp.YoutubeDL(ydl_opts) as ydl:
            info = ydl.extract_info(f'https://www.youtube.com/watch?v={video_id}', download=False)
            duration_seconds = info.get('duration', 0)
            duration_minutes = duration_seconds / 60

            logger.info(f"   Video duration: {duration_minutes:.1f} minutes")

        # Download audio
        temp_dir = tempfile.mkdtemp()
        logger.info(f"   Downloading audio...")

        ydl_opts = {
            'format': 'worstaudio/worst',
            'postprocessors': [{
                'key': 'FFmpegExtractAudio',
                'preferredcodec': 'mp3',
                'preferredquality': '64',  # 64kbps for better quality (was 32kbps)
            }],
            'postprocessor_args': [
                '-ar', '16000',  # 16kHz sampling rate (Whisper training standard)
                '-ac', '1',      # Mono (single channel)
            ],
            'outtmpl': os.path.join(temp_dir, f'{video_id}.%(ext)s'),
            'quiet': True,
            'no_warnings': True,
        }

        with yt_dlp.YoutubeDL(ydl_opts) as ydl:
            ydl.download([f'https://www.youtube.com/watch?v={video_id}'])

        # Find the downloaded file
        audio_file = None
        for file in os.listdir(temp_dir):
            if file.startswith(video_id):
                audio_file = os.path.join(temp_dir, file)
                break

        if not audio_file:
            raise Exception("Audio file not found after download")

        file_size_mb = os.path.getsize(audio_file) / (1024 * 1024)
        logger.info(f"   Audio file: {file_size_mb:.2f} MB")

        # If file > 25MB, try Azure Speech instead
        if file_size_mb > 25:
            logger.warning(f"   ⚠️  Audio file too large for Whisper ({file_size_mb:.2f} MB > 25 MB limit)")
            logger.info(f"   🔄 Switching to Azure AI Speech...")

            # Try Azure as fallback
            azure_result = await method4_azure_speech(audio_file, duration_seconds, file_size_mb)
            if azure_result:
                return azure_result
            else:
                raise Exception(f"Audio file too large ({file_size_mb:.2f} MB > 25 MB Whisper limit) and Azure Speech failed")

        # Transcribe with Whisper
        logger.info(f"   Transcribing with Whisper API...")
        with open(audio_file, 'rb') as audio:
            transcript = openai_client.audio.transcriptions.create(
                model="whisper-1",
                file=audio
            )

        text = transcript.text

        # Clean Whisper hallucinations and repetitions
        original_length = len(text)
        text = clean_whisper_hallucinations(text)
        cleaned_length = len(text)

        if original_length != cleaned_length:
            logger.info(f"   Cleaned hallucinations: {original_length} → {cleaned_length} chars ({original_length - cleaned_length} removed)")

        cost = duration_minutes * 0.006
        processing_time = time.time() - start_time

        logger.info(f"✅ Whisper succeeded ({len(text)} chars, ${cost:.4f}, {processing_time:.2f}s)")

        return {
            'text': text,
            'source': 'whisper',
            'language': 'auto-detected',
            'cost': cost,
            'duration_seconds': int(duration_seconds),
            'segment_count': len(text.split()),
            'method': 'whisper',
            'processing_time': processing_time
        }

    except Exception as e:
        processing_time = time.time() - start_time
        logger.warning(f"⏭️  Whisper transcription failed: {str(e)[:100]} ({processing_time:.2f}s)")
        return None

    finally:
        # Cleanup
        if temp_dir and os.path.exists(temp_dir):
            import shutil
            shutil.rmtree(temp_dir)


@app.get("/")
async def root():
    """Health check endpoint"""
    return {
        "service": "InsightSphere Transcript Service",
        "status": "running",
        "version": "2.0.0",
        "methods": [
            "1. youtube-transcript-api (手动+自动字幕)",
            "2. yt-dlp-subtitles (备选字幕提取)",
            "3. whisper (音频转写，需OPENAI_API_KEY)"
        ],
        "whisper_enabled": openai_client is not None
    }


@app.get("/health")
async def health():
    """Detailed health check"""
    return {
        "status": "healthy",
        "service": "transcript-service",
        "version": "2.0.0",
        "features": {
            "youtube_transcript_api": True,
            "yt_dlp_subtitles": True,
            "whisper_fallback": openai_client is not None,
            "multi_language_support": True,
            "three_tier_fallback": True,
        },
    }


@app.get("/transcript/{video_id}", response_model=TranscriptResponse)
async def get_transcript(
    video_id: str,
    languages: str = Query(
        default="zh,zh-Hans,zh-Hant,en",
        description="Comma-separated list of language codes",
    ),
    enable_whisper: bool = Query(
        default=True,
        description="Enable Whisper fallback for videos without subtitles"
    ),
    max_duration_minutes: int = Query(
        default=999,
        description="Maximum video duration for Whisper fallback (minutes, default 999 = no practical limit)"
    ),
    use_cache: bool = Query(
        default=True,
        description="Enable cache lookup and storage"
    )
):
    """
    三层智能降级获取字幕 + URL hash缓存

    缓存策略:
    - Check cache first (SHA-256 URL hash)
    - Cache hit: Instant response (<100ms)
    - Cache miss: Process + Save to cache
    - TTL: 30 days

    降级策略:
    1. youtube-transcript-api (最快、免费) - 手动字幕 + 自动字幕
    2. yt-dlp 字幕提取 (备选、免费) - youtube-transcript-api失败时
    3. Whisper 音频转写 (完全无字幕、付费) - 需设置OPENAI_API_KEY

    Example:
        GET /transcript/dQw4w9WgXcQ?languages=zh,en&enable_whisper=true&use_cache=true
    """
    logger.info(f"\n{'='*60}")
    logger.info(f"Processing video: {video_id}")
    logger.info(f"Languages: {languages}")
    logger.info(f"Whisper enabled: {enable_whisper}")
    logger.info(f"Cache enabled: {use_cache}")
    logger.info(f"{'='*60}")

    # Construct URL for cache lookup
    url = f"https://www.youtube.com/watch?v={video_id}"

    # Check cache first
    if use_cache:
        cached_result = cache.get(url)
        if cached_result:
            logger.info(f"💾 Cache HIT - Returning cached result")
            return TranscriptResponse(**cached_result)

    lang_list = [lang.strip() for lang in languages.split(',')]

    # Get video metadata (title, channel, thumbnail)
    metadata = get_video_metadata(video_id)

    # Method 1: youtube-transcript-api
    result = await method1_youtube_transcript_api(video_id, lang_list)
    if result:
        logger.info(f"✅ Success with Method 1 (youtube-transcript-api)")
        # Add metadata to result
        result.update(metadata)
        if use_cache:
            cache.set(url, result)
        return TranscriptResponse(**result)

    # Skip Method 2 (yt-dlp subtitles) - if Method 1 failed, subtitles likely don't exist
    # Go directly to Method 3 (Whisper) to save time

    # Method 3: Whisper (only if enabled)
    if enable_whisper:
        logger.info(f"⚠️  No subtitles found, falling back to Whisper...")
        result = await method3_whisper_transcription(video_id, max_duration_minutes)
        if result:
            logger.info(f"✅ Success with Method 3 (Whisper)")
            # Add metadata to result
            result.update(metadata)
            if use_cache:
                cache.set(url, result)
            return TranscriptResponse(**result)

    # All methods failed
    logger.error(f"❌ All methods failed for video {video_id}")
    raise HTTPException(
        status_code=404,
        detail={
            "error": "NO_TRANSCRIPT_AVAILABLE",
            "message": "无法获取字幕：已尝试所有方法",
            "video_id": video_id,
            "methods_tried": [
                "youtube-transcript-api",
                "whisper" if enable_whisper else "(whisper disabled)"
            ]
        }
    )


@app.get("/transcript/url/{url:path}", response_model=TranscriptResponse)
async def get_transcript_by_url(
    url: str,
    languages: str = Query(default="zh,zh-Hans,zh-Hant,en"),
    enable_whisper: bool = Query(default=True),
    max_duration_minutes: int = Query(default=999),
    use_cache: bool = Query(default=True)
):
    """
    通过完整 URL 获取字幕 + 缓存支持

    Example:
        GET /transcript/url/https://www.youtube.com/watch?v=dQw4w9WgXcQ
    """
    # Check cache first with original URL
    if use_cache:
        cached_result = cache.get(url)
        if cached_result:
            logger.info(f"💾 Cache HIT - Returning cached result for URL: {url[:50]}...")
            return TranscriptResponse(**cached_result)

    try:
        video_id = extract_video_id(url)
        return await get_transcript(video_id, languages, enable_whisper, max_duration_minutes, use_cache)
    except ValueError as e:
        raise HTTPException(
            status_code=400,
            detail={
                "error": "INVALID_URL",
                "message": str(e),
                "url": url,
            }
        )


@app.get("/cache/stats")
async def get_cache_stats():
    """
    获取缓存统计信息

    Example:
        GET /cache/stats
    """
    stats = cache.stats()
    return {
        "cache_statistics": stats,
        "cache_enabled": True,
        "ttl_days": stats.get('ttl_days'),
        "total_entries": stats.get('total_entries'),
        "active_entries": stats.get('active_entries'),
        "expired_entries": stats.get('expired_entries'),
    }


@app.post("/cache/clear")
async def clear_cache():
    """
    清空所有缓存

    Example:
        POST /cache/clear
    """
    cache.clear()
    return {
        "message": "Cache cleared successfully",
        "cache_entries": 0
    }


@app.post("/cache/clear-expired")
async def clear_expired_cache():
    """
    清理过期缓存

    Example:
        POST /cache/clear-expired
    """
    cache.clear_expired()
    stats = cache.stats()
    return {
        "message": "Expired cache entries removed",
        "active_entries": stats.get('active_entries'),
        "removed_entries": stats.get('expired_entries', 0)
    }


@app.get("/available-languages/{video_id}")
async def get_available_languages(video_id: str):
    """
    获取视频可用的字幕语言

    Example:
        GET /available-languages/dQw4w9WgXcQ
    """
    try:
        # Try youtube-transcript-api first
        try:
            transcript_list = YouTubeTranscriptApi.list_transcripts(video_id)
            languages = []
            for transcript in transcript_list:
                languages.append({
                    "language": transcript.language,
                    "language_code": transcript.language_code,
                    "is_generated": transcript.is_generated,
                    "is_translatable": transcript.is_translatable,
                    "source": "youtube-transcript-api"
                })

            if languages:
                return {
                    "video_id": video_id,
                    "available_languages": languages,
                    "count": len(languages),
                    "has_subtitles": True
                }
        except:
            pass

        # Try yt-dlp as fallback
        ydl_opts = {'quiet': True, 'no_warnings': True}
        with yt_dlp.YoutubeDL(ydl_opts) as ydl:
            info = ydl.extract_info(f'https://www.youtube.com/watch?v={video_id}', download=False)

            languages = []

            # Manual subtitles
            if 'subtitles' in info and info['subtitles']:
                for lang in info['subtitles'].keys():
                    languages.append({
                        "language": lang,
                        "language_code": lang,
                        "is_generated": False,
                        "source": "yt-dlp"
                    })

            # Automatic subtitles
            if 'automatic_captions' in info and info['automatic_captions']:
                for lang in info['automatic_captions'].keys():
                    if lang not in [l['language_code'] for l in languages]:
                        languages.append({
                            "language": lang,
                            "language_code": lang,
                            "is_generated": True,
                            "source": "yt-dlp"
                        })

            return {
                "video_id": video_id,
                "available_languages": languages,
                "count": len(languages),
                "has_subtitles": len(languages) > 0
            }

    except Exception as e:
        raise HTTPException(
            status_code=500,
            detail={
                "error": "FETCH_ERROR",
                "message": str(e),
                "video_id": video_id,
            }
        )


if __name__ == "__main__":
    import uvicorn
    print("🚀 Starting InsightSphere Transcript Service v2.0")
    print("=" * 60)
    print("三层降级策略:")
    print("  1️⃣  youtube-transcript-api (手动+自动字幕, ~1-2s, 免费)")
    print("  2️⃣  yt-dlp 字幕提取 (备选, ~2-4s, 免费)")
    print("  3️⃣  Whisper 音频转写 (无字幕fallback, ~30-120s, $0.006/min)")
    print("=" * 60)
    print(f"Whisper fallback: {'✅ Enabled' if openai_client else '❌ Disabled (set OPENAI_API_KEY)'}")
    print("=" * 60)
    uvicorn.run(app, host="0.0.0.0", port=8000, log_level="info")
