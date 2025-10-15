"""
InsightSphere Transcript Service
Fast and reliable YouTube transcript fetching microservice
"""

from fastapi import FastAPI, HTTPException, Query
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel
from typing import Optional, List
import re
import logging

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
    title="InsightSphere Transcript Service",
    description="High-performance YouTube transcript extraction service",
    version="1.0.0",
)

# Enable CORS for Node.js backend
app.add_middleware(
    CORSMiddleware,
    allow_origins=["http://localhost:3000", "http://127.0.0.1:3000"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)


class TranscriptResponse(BaseModel):
    text: str
    source: str  # 'youtube_manual' | 'youtube_auto'
    language: str
    cost: float
    duration_seconds: Optional[int] = None
    segment_count: int


class ErrorResponse(BaseModel):
    error: str
    message: str
    video_id: str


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
    """Clean and format transcript segments into readable text"""
    text_parts = []

    for segment in segments:
        text = segment.get('text', '').strip()
        if text:
            # Remove multiple spaces
            text = re.sub(r'\s+', ' ', text)
            text_parts.append(text)

    return ' '.join(text_parts)


@app.get("/")
async def root():
    """Health check endpoint"""
    return {
        "service": "InsightSphere Transcript Service",
        "status": "running",
        "version": "1.0.0",
    }


@app.get("/health")
async def health():
    """Detailed health check"""
    return {
        "status": "healthy",
        "service": "transcript-service",
        "features": {
            "youtube_transcript_api": True,
            "multi_language_support": True,
            "auto_fallback": True,
        },
    }


@app.get("/transcript/{video_id}", response_model=TranscriptResponse)
async def get_transcript(
    video_id: str,
    languages: str = Query(
        default="zh,zh-Hans,zh-Hant,en",
        description="Comma-separated list of language codes in priority order",
    ),
):
    """
    Get transcript for a YouTube video

    Tries multiple languages in priority order:
    1. Chinese variants (zh, zh-Hans, zh-Hant)
    2. English (en)
    3. Any other available language

    Example:
        GET /transcript/dQw4w9WgXcQ?languages=zh,en
    """
    logger.info(f"Fetching transcript for video: {video_id}")
    logger.info(f"Language priority: {languages}")

    try:
        # Parse language list
        lang_list = [lang.strip() for lang in languages.split(',')]

        # Try to get transcript with language priority
        transcript_list = YouTubeTranscriptApi.list_transcripts(video_id)

        # Try requested languages first
        for lang_code in lang_list:
            try:
                transcript = transcript_list.find_transcript([lang_code])
                segments = transcript.fetch()

                text = clean_transcript_text(segments)

                logger.info(f"✅ Got {lang_code} transcript ({len(segments)} segments, {len(text)} chars)")

                return TranscriptResponse(
                    text=text,
                    source="youtube_manual" if not transcript.is_generated else "youtube_auto",
                    language=transcript.language_code,
                    cost=0.0,
                    duration_seconds=int(segments[-1]['start'] + segments[-1]['duration']) if segments else None,
                    segment_count=len(segments),
                )
            except NoTranscriptFound:
                logger.info(f"⏭️  No transcript found for language: {lang_code}")
                continue

        # If no requested language found, try any available language
        logger.info("Trying any available language...")
        available_transcripts = list(transcript_list)

        if available_transcripts:
            # Get first available transcript
            transcript = available_transcripts[0]
            segments = transcript.fetch()
            text = clean_transcript_text(segments)

            logger.info(f"✅ Got {transcript.language_code} transcript (fallback)")

            return TranscriptResponse(
                text=text,
                source="youtube_manual" if not transcript.is_generated else "youtube_auto",
                language=transcript.language_code,
                cost=0.0,
                duration_seconds=int(segments[-1]['start'] + segments[-1]['duration']) if segments else None,
                segment_count=len(segments),
            )

        # No transcripts available at all
        raise HTTPException(
            status_code=404,
            detail={
                "error": "NO_TRANSCRIPT_AVAILABLE",
                "message": "No subtitles or transcripts available for this video",
                "video_id": video_id,
            },
        )

    except VideoUnavailable:
        logger.error(f"Video unavailable: {video_id}")
        raise HTTPException(
            status_code=404,
            detail={
                "error": "VIDEO_UNAVAILABLE",
                "message": "Video is unavailable or does not exist",
                "video_id": video_id,
            },
        )

    except TranscriptsDisabled:
        logger.error(f"Transcripts disabled: {video_id}")
        raise HTTPException(
            status_code=403,
            detail={
                "error": "TRANSCRIPTS_DISABLED",
                "message": "Subtitles are disabled for this video",
                "video_id": video_id,
            },
        )

    except Exception as e:
        logger.error(f"Error fetching transcript: {str(e)}")
        raise HTTPException(
            status_code=500,
            detail={
                "error": "FETCH_ERROR",
                "message": str(e),
                "video_id": video_id,
            },
        )


@app.get("/transcript/url/{url:path}", response_model=TranscriptResponse)
async def get_transcript_by_url(
    url: str,
    languages: str = Query(default="zh,zh-Hans,zh-Hant,en"),
):
    """
    Get transcript by full YouTube URL

    Example:
        GET /transcript/url/https://www.youtube.com/watch?v=dQw4w9WgXcQ
    """
    try:
        video_id = extract_video_id(url)
        return await get_transcript(video_id, languages)
    except ValueError as e:
        raise HTTPException(
            status_code=400,
            detail={
                "error": "INVALID_URL",
                "message": str(e),
                "url": url,
            },
        )


@app.get("/available-languages/{video_id}")
async def get_available_languages(video_id: str):
    """
    Get list of available transcript languages for a video

    Example:
        GET /available-languages/dQw4w9WgXcQ
    """
    try:
        transcript_list = YouTubeTranscriptApi.list_transcripts(video_id)

        languages = []
        for transcript in transcript_list:
            languages.append({
                "language": transcript.language,
                "language_code": transcript.language_code,
                "is_generated": transcript.is_generated,
                "is_translatable": transcript.is_translatable,
            })

        return {
            "video_id": video_id,
            "available_languages": languages,
            "count": len(languages),
        }

    except Exception as e:
        raise HTTPException(
            status_code=500,
            detail={
                "error": "FETCH_ERROR",
                "message": str(e),
                "video_id": video_id,
            },
        )


if __name__ == "__main__":
    import uvicorn
    uvicorn.run(app, host="0.0.0.0", port=8000, log_level="info")
