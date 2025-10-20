#!/bin/bash

# URL Validation Test Script
# 测试各种URL格式的验证

echo "🧪 Testing URL Validation"
echo "========================"
echo ""

# Test 1: Valid YouTube URLs
echo "✅ Test 1: Valid YouTube URLs"
echo ""

echo "1.1 Standard YouTube URL:"
curl -X POST http://localhost:3000/api/insights/generate \
  -H "Content-Type: application/json" \
  -d '{"url":"https://www.youtube.com/watch?v=dQw4w9WgXcQ"}' \
  2>/dev/null | jq -r '.message // .error'
echo ""

echo "1.2 YouTube Short URL (youtu.be):"
curl -X POST http://localhost:3000/api/insights/generate \
  -H "Content-Type: application/json" \
  -d '{"url":"https://youtu.be/dQw4w9WgXcQ"}' \
  2>/dev/null | jq -r '.message // .error'
echo ""

echo "1.3 YouTube Shorts:"
curl -X POST http://localhost:3000/api/insights/generate \
  -H "Content-Type: application/json" \
  -d '{"url":"https://www.youtube.com/shorts/abc123defgh"}' \
  2>/dev/null | jq -r '.message // .error'
echo ""

echo "1.4 YouTube Embed URL:"
curl -X POST http://localhost:3000/api/insights/generate \
  -H "Content-Type: application/json" \
  -d '{"url":"https://www.youtube.com/embed/dQw4w9WgXcQ"}' \
  2>/dev/null | jq -r '.message // .error'
echo ""

# Test 2: Invalid YouTube URLs
echo "❌ Test 2: Invalid YouTube URLs"
echo ""

echo "2.1 Missing video ID:"
curl -X POST http://localhost:3000/api/insights/generate \
  -H "Content-Type: application/json" \
  -d '{"url":"https://www.youtube.com/watch"}' \
  2>/dev/null | jq '.'
echo ""

echo "2.2 Invalid video ID length:"
curl -X POST http://localhost:3000/api/insights/generate \
  -H "Content-Type: application/json" \
  -d '{"url":"https://www.youtube.com/watch?v=abc"}' \
  2>/dev/null | jq '.'
echo ""

# Test 3: Podcast URLs
echo "🎙️ Test 3: Podcast URLs"
echo ""

echo "3.1 RSS Feed URL:"
curl -X POST http://localhost:3000/api/insights/generate \
  -H "Content-Type: application/json" \
  -d '{"url":"https://example.com/podcast/rss.xml"}' \
  2>/dev/null | jq '.'
echo ""

echo "3.2 Spotify Podcast:"
curl -X POST http://localhost:3000/api/insights/generate \
  -H "Content-Type: application/json" \
  -d '{"url":"https://open.spotify.com/show/abc123"}' \
  2>/dev/null | jq '.'
echo ""

echo "3.3 Apple Podcasts:"
curl -X POST http://localhost:3000/api/insights/generate \
  -H "Content-Type: application/json" \
  -d '{"url":"https://podcasts.apple.com/us/podcast/example/id123456"}' \
  2>/dev/null | jq '.'
echo ""

# Test 4: Invalid URLs
echo "❌ Test 4: Invalid/Unsupported URLs"
echo ""

echo "4.1 Not a URL:"
curl -X POST http://localhost:3000/api/insights/generate \
  -H "Content-Type: application/json" \
  -d '{"url":"not-a-url"}' \
  2>/dev/null | jq '.'
echo ""

echo "4.2 Random website:"
curl -X POST http://localhost:3000/api/insights/generate \
  -H "Content-Type: application/json" \
  -d '{"url":"https://google.com"}' \
  2>/dev/null | jq '.'
echo ""

echo "4.3 Empty URL:"
curl -X POST http://localhost:3000/api/insights/generate \
  -H "Content-Type: application/json" \
  -d '{"url":""}' \
  2>/dev/null | jq '.'
echo ""

echo "========================"
echo "✅ URL Validation Tests Complete!"
