import yt_dlp
import tempfile
import os

video_id = "lwPlrcfu4lo"
temp_dir = tempfile.mkdtemp()

ydl_opts = {
    'format': 'bestaudio/best',
    'postprocessors': [{
        'key': 'FFmpegExtractAudio',
        'preferredcodec': 'mp3',
        'preferredquality': '192',
    }],
    'outtmpl': os.path.join(temp_dir, f'{video_id}.%(ext)s'),
    'quiet': False,  # Changed to False to see output
    'no_warnings': False,
    'extractor_args': {
        'youtube': {
            'player_client': ['android', 'web'],
            'player_skip': ['webpage', 'configs']
        }
    },
    'http_headers': {
        'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36',
        'Accept': 'text/html,application/xhtml+xml,application/xml;q=0.9,*/*;q=0.8',
        'Accept-Language': 'en-us,en;q=0.5',
        'Sec-Fetch-Mode': 'navigate',
    }
}

try:
    print(f"Testing audio download for {video_id}...")
    with yt_dlp.YoutubeDL(ydl_opts) as ydl:
        info = ydl.extract_info(f'https://www.youtube.com/watch?v={video_id}', download=True)
        duration = info.get('duration', 0)
        print(f"✅ Success! Duration: {duration}s")
        print(f"📁 Temp dir: {temp_dir}")
        print(f"📄 Files: {os.listdir(temp_dir)}")
except Exception as e:
    print(f"❌ Error: {e}")
