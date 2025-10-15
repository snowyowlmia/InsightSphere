#!/bin/bash

# Test transcript extraction with timing
# Usage: ./test_transcripts.sh

echo "======================================"
echo "Testing Transcript Service"
echo "======================================"
echo ""

# Function to test a single video
test_video() {
    local url=$1
    local video_id=$2

    echo "📹 Testing Video: $video_id"
    echo "🔗 URL: $url"
    echo ""

    # Start timing
    START=$(date +%s.%N)

    # Make request
    RESPONSE=$(curl -s "http://localhost:3000/api/test/transcript?url=$url")

    # End timing
    END=$(date +%s.%N)
    DURATION=$(echo "$END - $START" | bc)

    # Check if success
    if echo "$RESPONSE" | grep -q '"success":true'; then
        echo "✅ SUCCESS"
        echo "$RESPONSE" | python3 -c "
import sys, json
try:
    data = json.load(sys.stdin)
    d = data['data']
    print(f'   Source: {d[\"source\"]}')
    print(f'   Language: {d[\"language\"]}')
    print(f'   Length: {d[\"textLength\"]:,} characters')
    print(f'   Cost: \${d[\"cost\"]:.4f}')
    print(f'   Processing Time: ${DURATION}s')
    print(f'   Preview: {d[\"textPreview\"][:200]}...')
except Exception as e:
    print(f'   Error parsing: {e}')
"
    else
        echo "❌ FAILED"
        echo "$RESPONSE" | python3 -c "
import sys, json
try:
    data = json.load(sys.stdin)
    print(f'   Error: {data.get(\"message\", \"Unknown error\")}')
    print(f'   Processing Time: ${DURATION}s')
except:
    print('   Raw response:', sys.stdin.read()[:200])
"
    fi

    echo ""
    echo "--------------------------------------"
    echo ""
}

# Test videos
test_video "https://www.youtube.com/watch?v=LCEmiRjPEtQ" "LCEmiRjPEtQ"
test_video "https://www.youtube.com/watch?v=sgD0UKYQC6Y" "sgD0UKYQC6Y"
test_video "https://www.youtube.com/watch?v=lwPlrcfu4lo" "lwPlrcfu4lo"

echo "======================================"
echo "Testing Complete"
echo "======================================"
