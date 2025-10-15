#!/bin/bash
# Test Cache Integration with main_final.py

echo "=========================================="
echo "Testing Cache Integration"
echo "=========================================="

# Clear existing cache
rm -rf .cache/transcripts.json

# Test video
VIDEO_ID="sgD0UKYQC6Y"
URL="https://www.youtube.com/watch?v=${VIDEO_ID}"

echo ""
echo "1. First request (Cache MISS - should fetch and cache)"
echo "----------------------------------------"
time curl -s "http://localhost:8000/transcript/${VIDEO_ID}?languages=zh&enable_whisper=false" | jq '{source, language, method, processing_time, text_length: (.text | length)}'

echo ""
echo "Waiting 2 seconds..."
sleep 2

echo ""
echo "2. Second request (Cache HIT - should be instant)"
echo "----------------------------------------"
time curl -s "http://localhost:8000/transcript/${VIDEO_ID}?languages=zh&enable_whisper=false" | jq '{source, language, method, processing_time, text_length: (.text | length)}'

echo ""
echo "3. Testing URL variations (should all hit cache)"
echo "----------------------------------------"

echo "  a) youtu.be format:"
time curl -s "http://localhost:8000/transcript/url/https://youtu.be/${VIDEO_ID}?languages=zh&enable_whisper=false" | jq '{source, method, text_length: (.text | length)}'

echo ""
echo "  b) URL with timestamp:"
time curl -s "http://localhost:8000/transcript/url/${URL}&t=100s?languages=zh&enable_whisper=false" | jq '{source, method, text_length: (.text | length)}'

echo ""
echo "4. Cache statistics"
echo "----------------------------------------"
curl -s "http://localhost:8000/cache/stats" | jq '.'

echo ""
echo "=========================================="
echo "Cache Integration Test Complete!"
echo "=========================================="
