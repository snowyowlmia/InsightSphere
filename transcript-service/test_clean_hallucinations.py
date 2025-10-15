#!/usr/bin/env python3
"""Test clean_whisper_hallucinations function"""

import re

def clean_whisper_hallucinations(text: str) -> str:
    """
    Clean common Whisper API hallucinations and repetitions
    - Remove repetitive single characters/tokens (e.g., "I I I", "- - -", "我 我 我")
    - Remove repetitive short phrases
    - Trim excessive whitespace
    """
    if not text:
        return text

    # Remove repetitive single tokens (space-separated) - matches any 1-3 char token
    # Pattern: matches 10+ consecutive repetitions of same token at the end
    # This handles: "I I I...", "- - -...", "我 我 我...", etc.
    text = re.sub(r'\s+([\S]{1,3})\s+(?:\1\s+){9,}$', '', text)

    # Also remove repetitive tokens in the middle (not just at end)
    # But be more conservative - require 15+ repetitions to avoid false positives
    text = re.sub(r'\s+([\S]{1,3})\s+(?:\1\s+){14,}', ' ', text)

    # Remove repetitive phrases (like "thank you" repeated)
    # Pattern: matches same 1-5 word phrase repeated 5+ times
    text = re.sub(r'\b(\w+(?:\s+\w+){0,4})\s+(?:\1\s+){4,}', r'\1 ', text)

    # Clean up excessive whitespace
    text = re.sub(r'\s+', ' ', text)
    text = text.strip()

    return text


# Test cases
test_cases = [
    {
        'name': 'Repetitive dashes',
        'input': '正文内容 - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -',
        'expected_cleaned': True
    },
    {
        'name': 'Repetitive "I"',
        'input': '正文内容 I I I I I I I I I I I I I I I I I I I I I I I I I I',
        'expected_cleaned': True
    },
    {
        'name': 'Repetitive "我"',
        'input': '正文内容 我 我 我 我 我 我 我 我 我 我 我 我 我 我 我 我',
        'expected_cleaned': True
    },
    {
        'name': 'Normal text with some dashes',
        'input': '正文内容 - 第一点 - 第二点 - 第三点',
        'expected_cleaned': False
    }
]

print("=" * 60)
print("Testing clean_whisper_hallucinations()")
print("=" * 60)

for test in test_cases:
    original = test['input']
    cleaned = clean_whisper_hallucinations(original)
    is_cleaned = len(cleaned) < len(original)

    print(f"\n{test['name']}:")
    print(f"  Original length: {len(original)}")
    print(f"  Cleaned length: {len(cleaned)}")
    print(f"  Removed: {len(original) - len(cleaned)} chars")
    print(f"  Expected cleaning: {test['expected_cleaned']}")
    print(f"  Actually cleaned: {is_cleaned}")
    print(f"  ✅ PASS" if is_cleaned == test['expected_cleaned'] else f"  ❌ FAIL")
    if len(cleaned) < 200:
        print(f"  Result: {cleaned[:200]}...")
    else:
        print(f"  Result: {cleaned[:200]}...")

print("\n" + "=" * 60)
print("Test Complete!")
print("=" * 60)
