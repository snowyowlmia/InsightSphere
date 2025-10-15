#!/usr/bin/env python3
"""
Transcript Cache Module
URL hash-based caching for transcript results

Features:
- SHA-256 URL hashing for deduplication
- JSON file-based storage (simple, fast for MVP)
- Automatic cache invalidation (30 days default)
- Thread-safe operations
- Easy migration to database later

Usage:
    from transcript_cache import TranscriptCache

    cache = TranscriptCache()

    # Check cache
    result = cache.get("https://www.youtube.com/watch?v=abc123")
    if result:
        print("Cache hit!")
    else:
        # Fetch transcript
        result = fetch_transcript(url)
        # Save to cache
        cache.set(url, result)
"""

import json
import hashlib
import os
from datetime import datetime, timedelta
from typing import Optional, Dict, Any
from pathlib import Path
import threading


class TranscriptCache:
    """
    Simple file-based cache for transcripts

    Benefits:
    - Reduces API costs by 50%+ (typical cache hit rate)
    - Instant response for cached videos
    - No database dependency (MVP)
    """

    def __init__(self, cache_dir: str = ".cache", ttl_days: int = 30):
        """
        Initialize cache

        Args:
            cache_dir: Directory to store cache files
            ttl_days: Time-to-live in days (default 30)
        """
        self.cache_dir = Path(cache_dir)
        self.cache_dir.mkdir(exist_ok=True)

        self.cache_file = self.cache_dir / "transcripts.json"
        self.ttl_days = ttl_days
        self._lock = threading.Lock()  # Thread-safe

        # Load existing cache
        self._cache = self._load_cache()

        print(f"✅ Transcript cache initialized: {self.cache_file}")
        print(f"   Cache entries: {len(self._cache)}")
        print(f"   TTL: {ttl_days} days")

    def _load_cache(self) -> Dict:
        """Load cache from file"""
        if self.cache_file.exists():
            try:
                with open(self.cache_file, 'r', encoding='utf-8') as f:
                    return json.load(f)
            except Exception as e:
                print(f"⚠️  Warning: Could not load cache ({e}), starting fresh")
                return {}
        return {}

    def _save_cache(self):
        """Save cache to file"""
        try:
            with open(self.cache_file, 'w', encoding='utf-8') as f:
                json.dump(self._cache, f, ensure_ascii=False, indent=2)
        except Exception as e:
            print(f"❌ Error saving cache: {e}")

    def _normalize_url(self, url: str) -> str:
        """
        Normalize URL for consistent hashing

        Handles:
        - https://youtu.be/abc123 → https://www.youtube.com/watch?v=abc123
        - https://www.youtube.com/watch?v=abc123&t=100 → ...?v=abc123
        - Case normalization
        """
        url = url.strip().lower()

        # YouTube short URL
        if 'youtu.be/' in url:
            video_id = url.split('youtu.be/')[1].split('?')[0].split('&')[0]
            return f'https://www.youtube.com/watch?v={video_id}'

        # YouTube standard URL
        if 'youtube.com/watch' in url:
            if 'v=' in url:
                video_id = url.split('v=')[1].split('&')[0]
                return f'https://www.youtube.com/watch?v={video_id}'

        # Podcast RSS or other URLs - just lowercase
        return url

    def _compute_hash(self, url: str) -> str:
        """Compute SHA-256 hash of normalized URL"""
        normalized = self._normalize_url(url)
        return hashlib.sha256(normalized.encode('utf-8')).hexdigest()

    def _is_expired(self, cached_at: str) -> bool:
        """Check if cache entry is expired"""
        try:
            cached_time = datetime.fromisoformat(cached_at)
            expiry_time = cached_time + timedelta(days=self.ttl_days)
            return datetime.now() > expiry_time
        except:
            return True  # Invalid timestamp = expired

    def get(self, url: str) -> Optional[Dict[str, Any]]:
        """
        Get cached transcript

        Returns:
            Cached result dict or None if not found/expired
        """
        with self._lock:
            url_hash = self._compute_hash(url)

            if url_hash not in self._cache:
                return None

            entry = self._cache[url_hash]

            # Check expiration
            if self._is_expired(entry.get('cached_at', '')):
                print(f"   🗑️  Cache expired for {url[:50]}...")
                del self._cache[url_hash]
                self._save_cache()
                return None

            print(f"   ✅ Cache HIT for {url[:50]}...")
            return entry.get('result')

    def set(self, url: str, result: Dict[str, Any]):
        """
        Cache transcript result

        Args:
            url: Original URL
            result: Transcript result dict
        """
        with self._lock:
            url_hash = self._compute_hash(url)
            normalized_url = self._normalize_url(url)

            entry = {
                'url': normalized_url,
                'url_hash': url_hash,
                'result': result,
                'cached_at': datetime.now().isoformat(),
            }

            self._cache[url_hash] = entry
            self._save_cache()

            print(f"   💾 Cached result for {url[:50]}...")

    def clear(self):
        """Clear all cache"""
        with self._lock:
            self._cache = {}
            self._save_cache()
            print(f"   🗑️  Cache cleared")

    def clear_expired(self):
        """Remove expired entries"""
        with self._lock:
            expired_keys = [
                key for key, entry in self._cache.items()
                if self._is_expired(entry.get('cached_at', ''))
            ]

            for key in expired_keys:
                del self._cache[key]

            if expired_keys:
                self._save_cache()
                print(f"   🗑️  Removed {len(expired_keys)} expired entries")

    def stats(self) -> Dict[str, Any]:
        """Get cache statistics"""
        with self._lock:
            total = len(self._cache)
            expired = sum(
                1 for entry in self._cache.values()
                if self._is_expired(entry.get('cached_at', ''))
            )

            return {
                'total_entries': total,
                'active_entries': total - expired,
                'expired_entries': expired,
                'cache_file': str(self.cache_file),
                'ttl_days': self.ttl_days
            }


# ============================================================
# Usage Example & Testing
# ============================================================

def test_cache():
    """Test cache functionality"""
    print("=" * 60)
    print("Transcript Cache Test")
    print("=" * 60)

    # Initialize cache
    cache = TranscriptCache(cache_dir=".cache", ttl_days=30)

    # Test URLs (different formats, same video)
    test_urls = [
        "https://www.youtube.com/watch?v=sgD0UKYQC6Y",
        "https://youtu.be/sgD0UKYQC6Y",
        "https://www.youtube.com/watch?v=sgD0UKYQC6Y&t=100s",
    ]

    # Mock transcript result
    mock_result = {
        'text': 'This is a test transcript...',
        'source': 'youtube_manual',
        'language': 'zh',
        'cost': 0.0
    }

    print("\n1. Testing cache SET")
    print("-" * 60)
    cache.set(test_urls[0], mock_result)

    print("\n2. Testing cache GET (should HIT for all variations)")
    print("-" * 60)
    for url in test_urls:
        result = cache.get(url)
        if result:
            print(f"   ✅ Found for: {url}")
        else:
            print(f"   ❌ Not found for: {url}")

    print("\n3. Testing cache GET (non-existent URL)")
    print("-" * 60)
    result = cache.get("https://www.youtube.com/watch?v=NONEXISTENT")
    if result:
        print(f"   ❌ Unexpected cache hit")
    else:
        print(f"   ✅ Correctly returned None")

    print("\n4. Cache Statistics")
    print("-" * 60)
    stats = cache.stats()
    for key, value in stats.items():
        print(f"   {key}: {value}")

    print("\n" + "=" * 60)
    print("Test Complete!")
    print("=" * 60)


if __name__ == "__main__":
    test_cache()
