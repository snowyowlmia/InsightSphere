"""
Transcript Service V3
Uses yt-dlp as primary method, Whisper API as fallback
"""

import logging
import json
import re
import tempfile
import os
from typing import Optional
from fastapi import FastAPI, HTTPException
from fastapi.responses import JSONResponse
import yt_dlp
from openai import OpenAI

# Configure logging
logging.basicConfig(
    level=logging.INFO,
    format='%(levelname)s:%(name)s:%(message)s'
)
logger = logging.getLogger(__name__)

app = FastAPI(title="Transcript Service V3", version="3.0.0")

# Initialize OpenAI client
OPENAI_API_KEY = os.getenv('OPENAI_API_KEY')
if not OPENAI_API_KEY:
    logger.warning("⚠️  OPENAI_API_KEY not set - Whisper fallback will not work")
    openai_client = None
else:
    openai_client = OpenAI(api_key=OPENAI_API_KEY)
    logger.info("✅ OpenAI client initialized")


def parse_subtitle_content(content: str) -> str:
    """Parse subtitle content (handles json3, VTT, and SRT formats)"""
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
                result = ' '.join(text_parts)
                logger.info(f"✅ Parsed json3 format: {len(text_parts)} segments")
                return result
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


async def get_transcript_ytdlp(video_id: str, languages: list) -> Optional[dict]:
    """
    Get transcript using yt-dlp
    Returns: dict with {text, language, source, segment_count} or None
    """
    logger.info(f"📥 Trying yt-dlp for video: {video_id}")

    ydl_opts = {
        'skip_download': True,
        'writesubtitles': True,
        'writeautomaticsub': True,
        'subtitleslangs': languages,
        'subtitlesformat': 'json3',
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
                            logger.info(f"✅ yt-dlp succeeded with manual subtitles ({lang})")
                            return {
                                'text': text,
                                'language': lang,
                                'source': 'youtube_manual',
                                'segment_count': len(text.split())
                            }

            # Check for automatic subtitles
            if 'automatic_captions' in info and info['automatic_captions']:
                for lang in languages:
                    if lang in info['automatic_captions']:
                        subtitle_url = info['automatic_captions'][lang][0]['url']
                        subtitle_content = ydl.urlopen(subtitle_url).read().decode('utf-8')
                        text = parse_subtitle_content(subtitle_content)

                        if text:
                            logger.info(f"✅ yt-dlp succeeded with auto captions ({lang})")
                            return {
                                'text': text,
                                'language': lang,
                                'source': 'youtube_auto',
                                'segment_count': len(text.split())
                            }

            logger.warning("⏭️  yt-dlp: No subtitles found")
            return None

    except Exception as e:
        logger.warning(f"⏭️  yt-dlp failed: {str(e)}")
        return None


async def download_audio_ytdlp(video_id: str) -> Optional[tuple]:
    """
    Download audio using yt-dlp with advanced bypass options
    Returns: (audio_file_path, duration_seconds) or None
    """
    logger.info(f"🎵 Downloading audio for video: {video_id}")

    # Create temporary directory
    temp_dir = tempfile.mkdtemp()
    output_path = os.path.join(temp_dir, f'{video_id}.mp3')

    ydl_opts = {
        'format': 'worstaudio/worst',  # Use lowest quality to minimize file size for Whisper (25MB limit)
        'postprocessors': [{
            'key': 'FFmpegExtractAudio',
            'preferredcodec': 'mp3',
            'preferredquality': '64',  # 64kbps is sufficient for speech recognition
        }],
        'outtmpl': os.path.join(temp_dir, f'{video_id}.%(ext)s'),
        'quiet': True,
        'no_warnings': True,
        # Add bypass options to avoid 403
        'extractor_args': {
            'youtube': {
                'player_client': ['android', 'web'],
                'player_skip': ['webpage', 'configs']
            }
        },
        'http_headers': {
            'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36',
            'Accept': 'text/html,application/xhtml+xml,application/xml;q=0.9,*/*;q=0.8',
            'Accept-Language': 'en-us,en;q=0.5',
            'Sec-Fetch-Mode': 'navigate',
        }
    }

    try:
        with yt_dlp.YoutubeDL(ydl_opts) as ydl:
            info = ydl.extract_info(f'https://www.youtube.com/watch?v={video_id}', download=True)
            duration = info.get('duration', 0)

            logger.info(f"✅ Audio downloaded: {output_path} ({duration}s)")
            return (output_path, duration)

    except Exception as e:
        logger.error(f"❌ Audio download failed: {str(e)}")
        return None


async def get_transcript_whisper(video_id: str) -> Optional[dict]:
    """
    Get transcript using OpenAI Whisper API
    Returns: dict with {text, language, source, cost} or None
    """
    if not openai_client:
        logger.error("❌ OpenAI client not initialized")
        return None

    logger.info(f"🎤 Trying Whisper API for video: {video_id}")

    # Download audio
    audio_result = await download_audio_ytdlp(video_id)
    if not audio_result:
        return None

    audio_path, duration = audio_result

    try:
        # Transcribe with Whisper
        with open(audio_path, 'rb') as audio_file:
            transcript = openai_client.audio.transcriptions.create(
                model="whisper-1",
                file=audio_file,
                response_format="verbose_json"
            )

        # Calculate cost: $0.006 per minute
        duration_minutes = duration / 60.0
        cost = duration_minutes * 0.006

        logger.info(f"✅ Whisper succeeded ({transcript.language})")
        logger.info(f"💰 Cost: ${cost:.4f} ({duration_minutes:.2f} minutes)")

        return {
            'text': transcript.text,
            'language': transcript.language,
            'source': 'whisper',
            'cost': cost,
            'duration_seconds': duration,
            'segment_count': len(transcript.text.split())
        }

    except Exception as e:
        logger.error(f"❌ Whisper failed: {str(e)}")
        return None

    finally:
        # Clean up temporary audio file
        try:
            if os.path.exists(audio_path):
                os.remove(audio_path)
                os.rmdir(os.path.dirname(audio_path))
        except Exception as e:
            logger.warning(f"Failed to clean up temp file: {e}")


@app.get("/")
async def root():
    """Root endpoint"""
    return {
        "service": "Transcript Service V3",
        "version": "3.0.0",
        "methods": {
            "primary": "yt-dlp (manual + auto subtitles)",
            "fallback": "OpenAI Whisper API"
        },
        "endpoints": {
            "/health": "Health check",
            "/transcript/{video_id}": "Get transcript for video"
        }
    }


@app.get("/health")
async def health():
    """Health check endpoint"""
    return {
        "status": "healthy",
        "service": "transcript-service-v3",
        "features": {
            "ytdlp": True,
            "whisper": openai_client is not None
        }
    }


@app.get("/transcript/{video_id}")
async def get_transcript(video_id: str, languages: str = "zh,zh-Hans,zh-Hant,en"):
    """
    Get transcript for a YouTube video

    Priority:
    1. yt-dlp manual subtitles (free, best quality)
    2. yt-dlp auto-generated subtitles (free, good quality)
    3. Whisper API (paid, $0.006/min)

    Args:
        video_id: YouTube video ID
        languages: Comma-separated language codes (e.g., "zh,en")

    Returns:
        {
            "text": "transcript text",
            "source": "youtube_manual" | "youtube_auto" | "whisper",
            "language": "zh-Hans",
            "cost": 0.0,
            "duration_seconds": 300,
            "segment_count": 1234,
            "method_used": "yt-dlp" | "whisper"
        }
    """
    logger.info(f"📺 Fetching transcript for: {video_id}")

    # Parse language list
    lang_list = [lang.strip() for lang in languages.split(',')]
    logger.info(f"🌐 Language priority: {lang_list}")

    # Method 1: Try yt-dlp
    result = await get_transcript_ytdlp(video_id, lang_list)
    if result:
        return JSONResponse({
            **result,
            "cost": 0.0,
            "method_used": "yt-dlp"
        })

    # Method 2: Try Whisper API
    logger.info("🎤 No subtitles found, falling back to Whisper API...")
    result = await get_transcript_whisper(video_id)
    if result:
        return JSONResponse({
            **result,
            "method_used": "whisper"
        })

    # No method worked
    raise HTTPException(
        status_code=404,
        detail={
            "error": "NO_TRANSCRIPT_AVAILABLE",
            "message": "No subtitles available and Whisper transcription failed.",
            "video_id": video_id,
            "methods_tried": ["yt-dlp", "whisper"]
        }
    )


if __name__ == "__main__":
    import uvicorn
    uvicorn.run(app, host="0.0.0.0", port=8000)
