"""
InsightSphere Transcript Service V2
Dual-fallback strategy: youtube-transcript-api → yt-dlp → Whisper
"""

from fastapi import FastAPI, HTTPException, Query
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel
from typing import Optional, List
import re
import logging
import yt_dlp
import tempfile
import os

from youtube_transcript_api import YouTubeTranscriptApi
from youtube_transcript_api._errors import (
    TranscriptsDisabled,
    NoTranscriptFound,
    VideoUnavailable,
)

# Configure logging
logging.basicConfig(level=logging.INFO)
logger = logging.getLogger(__name__)

app = FastAPI(
    title="InsightSphere Transcript Service V2",
    description="Dual-fallback transcript extraction: youtube-transcript-api + yt-dlp",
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
    source: str  # 'youtube_api' | 'yt_dlp' | 'whisper'
    language: str
    cost: float
    duration_seconds: Optional[int] = None
    segment_count: int
    method_used: str  # Which extraction method succeeded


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


def clean_transcript_text(segments: List[dict]) -> str:
    """Clean and format transcript segments"""
    text_parts = []
    for segment in segments:
        text = segment.get('text', '').strip()
        if text:
            text = re.sub(r'\s+', ' ', text)
            text_parts.append(text)
    return ' '.join(text_parts)


async def get_transcript_youtube_api(
    video_id: str, languages: List[str]
) -> Optional[TranscriptResponse]:
    """
    Method 1: Use youtube-transcript-api (fastest)
    """
    try:
        logger.info("🔄 Method 1: Trying youtube-transcript-api...")
        transcript_list = YouTubeTranscriptApi.list_transcripts(video_id)

        # Try requested languages
        for lang_code in languages:
            try:
                transcript = transcript_list.find_transcript([lang_code])
                segments = transcript.fetch()
                text = clean_transcript_text(segments)

                logger.info(f"✅ youtube-transcript-api succeeded ({lang_code})")

                return TranscriptResponse(
                    text=text,
                    source="youtube_manual" if not transcript.is_generated else "youtube_auto",
                    language=transcript.language_code,
                    cost=0.0,
                    duration_seconds=int(segments[-1]['start'] + segments[-1]['duration']) if segments else None,
                    segment_count=len(segments),
                    method_used="youtube-transcript-api",
                )
            except NoTranscriptFound:
                continue

        # Try any available language
        available = list(transcript_list)
        if available:
            transcript = available[0]
            segments = transcript.fetch()
            text = clean_transcript_text(segments)

            logger.info(f"✅ youtube-transcript-api succeeded (fallback: {transcript.language_code})")

            return TranscriptResponse(
                text=text,
                source="youtube_manual" if not transcript.is_generated else "youtube_auto",
                language=transcript.language_code,
                cost=0.0,
                duration_seconds=int(segments[-1]['start'] + segments[-1]['duration']) if segments else None,
                segment_count=len(segments),
                method_used="youtube-transcript-api",
            )

    except Exception as e:
        logger.warning(f"⏭️  youtube-transcript-api failed: {str(e)}")

    return None


async def get_transcript_ytdlp(
    video_id: str, languages: List[str]
) -> Optional[TranscriptResponse]:
    """
    Method 2: Use yt-dlp (more reliable, slightly slower)
    """
    try:
        logger.info("🔄 Method 2: Trying yt-dlp...")

        # Language preference string
        lang_str = ','.join(languages)

        ydl_opts = {
            'writesubtitles': True,
            'writeautomaticsub': True,
            'subtitleslangs': languages,
            'skip_download': True,
            'quiet': True,
            'no_warnings': True,
            'extract_flat': False,
        }

        with yt_dlp.YoutubeDL(ydl_opts) as ydl:
            info = ydl.extract_info(
                f'https://www.youtube.com/watch?v={video_id}',
                download=False
            )

            if not info:
                return None

            # Try manual subtitles first
            subtitles = info.get('subtitles', {})
            automatic_captions = info.get('automatic_captions', {})

            # Combine both, preferring manual
            all_subs = {**automatic_captions, **subtitles}

            if not all_subs:
                logger.warning("⏭️  yt-dlp: No subtitles found")
                return None

            # Try requested languages
            for lang in languages:
                if lang in all_subs:
                    sub_list = all_subs[lang]
                    if sub_list:
                        # Get the subtitle text (yt-dlp provides it directly)
                        subtitle_url = sub_list[0]['url']

                        # Download subtitle content
                        import urllib.request
                        with urllib.request.urlopen(subtitle_url) as response:
                            content = response.read().decode('utf-8')

                        # Parse VTT or SRT format
                        text = parse_subtitle_content(content)

                        is_manual = lang in subtitles

                        logger.info(f"✅ yt-dlp succeeded ({lang})")

                        return TranscriptResponse(
                            text=text,
                            source="youtube_manual" if is_manual else "youtube_auto",
                            language=lang,
                            cost=0.0,
                            duration_seconds=int(info.get('duration', 0)),
                            segment_count=content.count('\n\n'),  # Rough estimate
                            method_used="yt-dlp",
                        )

            # Fallback: use first available language
            first_lang = list(all_subs.keys())[0]
            sub_list = all_subs[first_lang]
            if sub_list:
                subtitle_url = sub_list[0]['url']
                import urllib.request
                with urllib.request.urlopen(subtitle_url) as response:
                    content = response.read().decode('utf-8')

                text = parse_subtitle_content(content)

                logger.info(f"✅ yt-dlp succeeded (fallback: {first_lang})")

                return TranscriptResponse(
                    text=text,
                    source="youtube_auto",
                    language=first_lang,
                    cost=0.0,
                    duration_seconds=int(info.get('duration', 0)),
                    segment_count=content.count('\n\n'),
                    method_used="yt-dlp",
                )

    except Exception as e:
        logger.warning(f"⏭️  yt-dlp failed: {str(e)}")

    return None


def parse_subtitle_content(content: str) -> str:
    """Parse subtitle content (handles json3, VTT, and SRT formats)"""
    import json

    # Try parsing as JSON first (yt-dlp json3 format)
    try:
        data = json.loads(content)
        if 'events' in data:
            # Extract utf8 text from events
            text_parts = []
            for event in data.get('events', []):
                if 'segs' in event:
                    for seg in event.get('segs', []):
                        if 'utf8' in seg:
                            text = seg['utf8'].strip()
                            if text:
                                text_parts.append(text)

            if text_parts:
                logger.info(f"✅ Parsed json3 format: {len(text_parts)} segments")
                return ' '.join(text_parts)
    except json.JSONDecodeError:
        pass
    except Exception as e:
        logger.warning(f"Failed to parse as json3: {e}")

    # Fallback to VTT/SRT parsing
    lines = content.split('\n')
    text_lines = []

    for line in lines:
        line = line.strip()
        # Skip WEBVTT header, timestamps, and empty lines
        if (line and
            not line.startswith('WEBVTT') and
            not line.startswith('Kind:') and
            not line.startswith('Language:') and
            '-->' not in line and
            not line.isdigit()):
            # Remove HTML tags
            line = re.sub(r'<[^>]+>', '', line)
            text_lines.append(line)

    return ' '.join(text_lines)


@app.get("/")
async def root():
    """Health check endpoint"""
    return {
        "service": "InsightSphere Transcript Service V2",
        "status": "running",
        "version": "2.0.0",
        "methods": ["youtube-transcript-api", "yt-dlp", "whisper (planned)"],
    }


@app.get("/health")
async def health():
    """Detailed health check"""
    return {
        "status": "healthy",
        "service": "transcript-service-v2",
        "features": {
            "youtube_transcript_api": True,
            "yt_dlp": True,
            "dual_fallback": True,
            "multi_language_support": True,
        },
    }


@app.get("/transcript/{video_id}", response_model=TranscriptResponse)
async def get_transcript(
    video_id: str,
    languages: str = Query(
        default="zh,zh-Hans,zh-Hant,en",
        description="Comma-separated list of language codes",
    ),
):
    """
    Get transcript with dual-fallback strategy

    1. youtube-transcript-api (fastest, < 1s)
    2. yt-dlp (more reliable, < 2s)
    3. Error (Whisper not implemented yet)
    """
    logger.info(f"📺 Fetching transcript for: {video_id}")
    lang_list = [lang.strip() for lang in languages.split(',')]

    # Method 1: youtube-transcript-api
    result = await get_transcript_youtube_api(video_id, lang_list)
    if result:
        return result

    # Method 2: yt-dlp
    result = await get_transcript_ytdlp(video_id, lang_list)
    if result:
        return result

    # No subtitles found
    raise HTTPException(
        status_code=404,
        detail={
            "error": "NO_TRANSCRIPT_AVAILABLE",
            "message": "No subtitles available with either method. Consider using Whisper API.",
            "video_id": video_id,
            "methods_tried": ["youtube-transcript-api", "yt-dlp"],
        },
    )


@app.get("/transcript/url/{url:path}", response_model=TranscriptResponse)
async def get_transcript_by_url(
    url: str,
    languages: str = Query(default="zh,zh-Hans,zh-Hant,en"),
):
    """Get transcript by full YouTube URL"""
    try:
        video_id = extract_video_id(url)
        return await get_transcript(video_id, languages)
    except ValueError as e:
        raise HTTPException(
            status_code=400,
            detail={"error": "INVALID_URL", "message": str(e), "url": url},
        )


if __name__ == "__main__":
    import uvicorn
    uvicorn.run(app, host="0.0.0.0", port=8000, log_level="info")
