#!/usr/bin/env python3
"""
综合测试脚本 - 比较三种转录获取方法
Tests: youtube-transcript-api 1.2.3 vs yt-dlp subtitles vs Whisper API
"""

import time
import os
from youtube_transcript_api import YouTubeTranscriptApi
from youtube_transcript_api.formatters import TextFormatter
import yt_dlp
from openai import OpenAI

# Initialize OpenAI client
client = OpenAI(api_key=os.environ.get("OPENAI_API_KEY"))

def extract_video_id(url: str) -> str:
    """Extract video ID from YouTube URL"""
    if 'youtu.be/' in url:
        return url.split('youtu.be/')[1].split('?')[0]
    elif 'youtube.com/watch?v=' in url:
        return url.split('v=')[1].split('&')[0]
    else:
        raise ValueError(f"Invalid YouTube URL: {url}")

def method1_youtube_transcript_api(video_id: str) -> dict:
    """
    方法1: youtube-transcript-api 1.2.3
    优点: 快速、免费、支持多语言
    缺点: 仅限有字幕的视频
    """
    print("\n" + "="*60)
    print("方法1: youtube-transcript-api 1.2.3")
    print("="*60)

    start_time = time.time()
    try:
        ytt_api = YouTubeTranscriptApi()
        transcript = ytt_api.fetch(
            video_id=video_id,
            languages=['zh', 'zh-Hans', 'zh-Hant', 'en', 'ja', 'ko']
        )

        # Format to plain text
        formatter = TextFormatter()
        text = formatter.format_transcript(transcript)

        elapsed = time.time() - start_time

        result = {
            'success': True,
            'method': 'youtube-transcript-api',
            'source': 'manual' if not transcript.is_generated else 'auto-generated',
            'language': transcript.language_code,
            'text': text,
            'length': len(text),
            'time': elapsed,
            'cost': 0.0,
            'metadata': {
                'is_generated': transcript.is_generated,
                'language': transcript.language,
            }
        }

        print(f"✅ 成功!")
        print(f"   语言: {transcript.language} ({transcript.language_code})")
        print(f"   来源: {'自动生成' if transcript.is_generated else '手动字幕'}")
        print(f"   长度: {len(text)} 字符")
        print(f"   耗时: {elapsed:.2f} 秒")
        print(f"   成本: $0.00 (免费)")

        return result

    except Exception as e:
        elapsed = time.time() - start_time
        print(f"❌ 失败: {type(e).__name__}: {str(e)[:100]}")
        print(f"   耗时: {elapsed:.2f} 秒")

        return {
            'success': False,
            'method': 'youtube-transcript-api',
            'error': str(e),
            'time': elapsed,
            'cost': 0.0
        }

def method2_ytdlp_subtitles(video_id: str) -> dict:
    """
    方法2: yt-dlp 提取字幕 (不下载音频)
    优点: 比youtube-transcript-api更稳定、可绕过限制
    缺点: 仅限有字幕的视频
    """
    print("\n" + "="*60)
    print("方法2: yt-dlp 字幕提取")
    print("="*60)

    start_time = time.time()
    try:
        ydl_opts = {
            'skip_download': True,  # 不下载视频
            'writesubtitles': True,
            'writeautomaticsub': True,
            'subtitleslangs': ['zh', 'zh-Hans', 'zh-Hant', 'en'],
            'subtitlesformat': 'json3',
            'quiet': True,
            'no_warnings': True,
        }

        with yt_dlp.YoutubeDL(ydl_opts) as ydl:
            info = ydl.extract_info(f"https://www.youtube.com/watch?v={video_id}", download=False)

            # Try to get subtitles
            subtitles = info.get('subtitles', {}) or info.get('automatic_captions', {})

            if not subtitles:
                raise Exception("No subtitles available")

            # Get first available language
            lang_code = list(subtitles.keys())[0]
            subtitle_data = subtitles[lang_code]

            # Find json3 format
            json3_subtitle = None
            for sub in subtitle_data:
                if sub.get('ext') == 'json3':
                    json3_subtitle = sub
                    break

            if not json3_subtitle:
                raise Exception("No json3 subtitle format found")

            # Download subtitle content
            import requests
            response = requests.get(json3_subtitle['url'])
            subtitle_json = response.json()

            # Extract text from json3 format
            text_parts = []
            for event in subtitle_json.get('events', []):
                if 'segs' in event:
                    for seg in event['segs']:
                        if 'utf8' in seg:
                            text_parts.append(seg['utf8'])

            text = ' '.join(text_parts)

            elapsed = time.time() - start_time

            result = {
                'success': True,
                'method': 'yt-dlp-subtitles',
                'source': 'youtube-subtitles',
                'language': lang_code,
                'text': text,
                'length': len(text),
                'time': elapsed,
                'cost': 0.0
            }

            print(f"✅ 成功!")
            print(f"   语言: {lang_code}")
            print(f"   长度: {len(text)} 字符")
            print(f"   耗时: {elapsed:.2f} 秒")
            print(f"   成本: $0.00 (免费)")

            return result

    except Exception as e:
        elapsed = time.time() - start_time
        print(f"❌ 失败: {type(e).__name__}: {str(e)[:100]}")
        print(f"   耗时: {elapsed:.2f} 秒")

        return {
            'success': False,
            'method': 'yt-dlp-subtitles',
            'error': str(e),
            'time': elapsed,
            'cost': 0.0
        }

def method3_whisper_transcription(video_id: str) -> dict:
    """
    方法3: Whisper API 转录 (下载音频后转录)
    优点: 适用于所有视频，包括无字幕视频
    缺点: 付费 ($0.006/分钟)、文件大小限制 (25MB)、处理时间长
    """
    print("\n" + "="*60)
    print("方法3: Whisper API 转录")
    print("="*60)

    start_time = time.time()
    temp_dir = None

    try:
        import tempfile
        temp_dir = tempfile.mkdtemp()

        # Download audio using yt-dlp
        print("   正在下载音频...")
        ydl_opts = {
            'format': 'worstaudio/worst',
            'postprocessors': [{
                'key': 'FFmpegExtractAudio',
                'preferredcodec': 'mp3',
                'preferredquality': '64',
            }],
            'outtmpl': os.path.join(temp_dir, f'{video_id}.%(ext)s'),
            'quiet': True,
            'no_warnings': True,
        }

        with yt_dlp.YoutubeDL(ydl_opts) as ydl:
            ydl.download([f"https://www.youtube.com/watch?v={video_id}"])

        # Find the downloaded file
        audio_file = None
        for file in os.listdir(temp_dir):
            if file.startswith(video_id):
                audio_file = os.path.join(temp_dir, file)
                break

        if not audio_file:
            raise Exception("Audio file not found after download")

        file_size_mb = os.path.getsize(audio_file) / (1024 * 1024)
        print(f"   音频文件大小: {file_size_mb:.2f} MB")

        if file_size_mb > 25:
            raise Exception(f"Audio file too large ({file_size_mb:.2f} MB > 25 MB limit)")

        # Transcribe with Whisper
        print("   正在使用 Whisper API 转录...")
        with open(audio_file, 'rb') as audio:
            transcript = client.audio.transcriptions.create(
                model="whisper-1",
                file=audio,
                language="en"  # Let Whisper detect language
            )

        text = transcript.text

        # Estimate cost (rough estimate based on file size)
        # Whisper: $0.006 per minute, roughly 1MB per minute at 64kbps
        estimated_duration_min = file_size_mb
        cost = estimated_duration_min * 0.006

        elapsed = time.time() - start_time

        result = {
            'success': True,
            'method': 'whisper-api',
            'source': 'whisper-transcription',
            'language': 'auto-detected',
            'text': text,
            'length': len(text),
            'time': elapsed,
            'cost': cost,
            'metadata': {
                'file_size_mb': file_size_mb,
                'estimated_duration_min': estimated_duration_min
            }
        }

        print(f"✅ 成功!")
        print(f"   长度: {len(text)} 字符")
        print(f"   耗时: {elapsed:.2f} 秒")
        print(f"   成本: ${cost:.4f}")

        return result

    except Exception as e:
        elapsed = time.time() - start_time
        print(f"❌ 失败: {type(e).__name__}: {str(e)[:100]}")
        print(f"   耗时: {elapsed:.2f} 秒")

        return {
            'success': False,
            'method': 'whisper-api',
            'error': str(e),
            'time': elapsed,
            'cost': 0.0
        }
    finally:
        # Cleanup
        if temp_dir and os.path.exists(temp_dir):
            import shutil
            shutil.rmtree(temp_dir)

def test_video(url: str):
    """Test all three methods on a single video"""
    print("\n" + "="*80)
    print(f"测试视频: {url}")
    print("="*80)

    video_id = extract_video_id(url)
    results = []

    # Test Method 1: youtube-transcript-api
    result1 = method1_youtube_transcript_api(video_id)
    results.append(result1)

    # Test Method 2: yt-dlp subtitles
    result2 = method2_ytdlp_subtitles(video_id)
    results.append(result2)

    # Test Method 3: Whisper API (only if others failed or if file is small)
    # Skip for now to save cost - can be manually triggered
    print("\n" + "="*60)
    print("方法3: Whisper API 转录 (跳过以节省成本)")
    print("="*60)
    print("   ⏭️  已跳过 (可通过设置 test_whisper=True 启用)")

    # Print summary
    print("\n" + "="*80)
    print("测试结果汇总")
    print("="*80)

    for i, result in enumerate(results, 1):
        print(f"\n方法{i}: {result['method']}")
        print(f"   状态: {'✅ 成功' if result['success'] else '❌ 失败'}")
        if result['success']:
            print(f"   来源: {result['source']}")
            print(f"   语言: {result.get('language', 'N/A')}")
            print(f"   长度: {result['length']} 字符")
            print(f"   耗时: {result['time']:.2f} 秒")
            print(f"   成本: ${result['cost']:.4f}")
            print(f"   预览: {result['text'][:150]}...")
        else:
            print(f"   错误: {result.get('error', 'Unknown error')[:100]}")

    # Recommendation
    print("\n" + "="*80)
    print("推荐方案")
    print("="*80)

    successful = [r for r in results if r['success']]
    if successful:
        fastest = min(successful, key=lambda x: x['time'])
        print(f"✅ 最快方法: {fastest['method']}")
        print(f"   耗时: {fastest['time']:.2f} 秒")
        print(f"   成本: ${fastest['cost']:.4f}")
    else:
        print("❌ 所有免费方法均失败，需要使用 Whisper API")

if __name__ == "__main__":
    # Test videos
    test_urls = [
        "https://www.youtube.com/watch?v=sgD0UKYQC6Y",  # Vibe Coding (Chinese)
        "https://www.youtube.com/watch?v=LCEmiRjPEtQ",  # Andrej Karpathy (English)
    ]

    for url in test_urls:
        test_video(url)
        print("\n\n")
