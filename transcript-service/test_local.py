"""
Test script to diagnose YouTube transcript issues
Run this to test with your own video URLs
"""

from youtube_transcript_api import YouTubeTranscriptApi
from youtube_transcript_api._errors import TranscriptsDisabled, NoTranscriptFound, VideoUnavailable
import sys


def test_video(video_id: str):
    """Test transcript fetching for a specific video"""
    print(f"\n{'='*60}")
    print(f"Testing video ID: {video_id}")
    print(f"{'='*60}\n")

    try:
        # List all available transcripts
        print("📝 Getting available transcripts...")
        transcript_list = YouTubeTranscriptApi.list_transcripts(video_id)

        print("\n✅ Available transcripts:")
        for transcript in transcript_list:
            print(f"  - {transcript.language} ({transcript.language_code})")
            print(f"    Generated: {transcript.is_generated}")
            print(f"    Translatable: {transcript.is_translatable}")

        # Try to get English transcript
        print("\n🎯 Fetching English transcript...")
        transcript = transcript_list.find_transcript(['en'])
        segments = transcript.fetch()

        print(f"\n✅ SUCCESS! Got {len(segments)} segments")
        print(f"\n📄 First 3 segments:")
        for i, seg in enumerate(segments[:3]):
            print(f"  [{i+1}] {seg['text']}")

        # Get full text
        full_text = ' '.join([s['text'] for s in segments])
        print(f"\n📊 Total characters: {len(full_text)}")
        print(f"\n📄 First 300 characters:")
        print(f'"{full_text[:300]}..."')

        return True

    except VideoUnavailable:
        print("❌ ERROR: Video is unavailable or does not exist")
        return False

    except TranscriptsDisabled:
        print("❌ ERROR: Subtitles are disabled for this video")
        return False

    except NoTranscriptFound as e:
        print(f"❌ ERROR: No transcript found - {str(e)}")
        print("\n💡 Try these video IDs that usually have subtitles:")
        print("  - rStL7niR7gs (TED: Do schools kill creativity?)")
        print("  - L_Guz73e6fw (Lex Fridman Podcast)")
        return False

    except Exception as e:
        print(f"❌ ERROR: {type(e).__name__}: {str(e)}")
        return False


if __name__ == "__main__":
    print("🧪 YouTube Transcript API Test")
    print("================================\n")

    # Test with command line argument or default videos
    if len(sys.argv) > 1:
        video_id = sys.argv[1]
    else:
        print("💡 Usage: python3 test_local.py VIDEO_ID")
        print("\n📺 Testing with default video...")
        video_id = "rStL7niR7gs"  # TED Talk - Do schools kill creativity

    success = test_video(video_id)

    if success:
        print("\n✅ Test passed! Transcript service should work with this video.")
    else:
        print("\n❌ Test failed. Try a different video ID.")

    print("\n" + "="*60)
    print("To test with your own video:")
    print("  python3 test_local.py YOUR_VIDEO_ID")
    print("="*60 + "\n")
