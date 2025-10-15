/**
 * Simplified YouTube Transcript Service
 * Focuses on getting subtitles with multi-language support
 */

import { YoutubeTranscript } from 'youtube-transcript';
import { extractYouTubeVideoId } from '../utils/hash';
import { TranscriptResult } from '../types';

/**
 * Get transcript with language fallback strategy
 * Try: default language → English → Chinese → any available
 */
export async function getTranscript(youtubeUrl: string): Promise<TranscriptResult> {
  const videoId = extractYouTubeVideoId(youtubeUrl);

  if (!videoId) {
    throw new Error('Invalid YouTube URL');
  }

  console.log(`🎥 Getting transcript for video: ${videoId}`);

  // Try multiple languages in order of preference
  const languagePriority = ['en', 'zh', 'zh-Hans', 'zh-Hant', 'ja', 'es', 'fr', 'de'];

  for (const lang of languagePriority) {
    try {
      console.log(`📝 Trying to fetch transcript in language: ${lang}`);

      const transcriptData = await YoutubeTranscript.fetchTranscript(videoId, {
        lang: lang,
      });

      if (transcriptData && transcriptData.length > 0) {
        const transcript = transcriptData
          .map((segment: any) => segment.text)
          .join(' ')
          .trim();

        console.log(`✅ Got ${lang} transcript (${transcript.length} chars)`);

        return {
          text: transcript,
          source: 'youtube_manual',  // Could be manual or auto-generated
          language: lang,
          cost: 0,
        };
      }
    } catch (error: any) {
      // Continue to next language
      console.log(`⏭️  No transcript found for ${lang}, trying next language...`);
      continue;
    }
  }

  // If we get here, no subtitles were found in any language
  console.log('⚠️  No YouTube subtitles found in any language');
  throw new Error('No subtitles available for this video. Whisper API not implemented yet.');
}

/**
 * Simpler version that just tries to get any available transcript
 */
export async function getAnyTranscript(youtubeUrl: string): Promise<TranscriptResult> {
  const videoId = extractYouTubeVideoId(youtubeUrl);

  if (!videoId) {
    throw new Error('Invalid YouTube URL');
  }

  console.log(`🎥 Getting any available transcript for: ${videoId}`);

  try {
    // Try without specifying language - youtube-transcript will use default
    const transcriptData = await YoutubeTranscript.fetchTranscript(videoId);

    if (transcriptData && transcriptData.length > 0) {
      const transcript = transcriptData
        .map((segment: any) => segment.text)
        .join(' ')
        .trim();

      console.log(`✅ Got transcript (${transcript.length} chars)`);

      return {
        text: transcript,
        source: 'youtube_manual',
        language: 'auto',  // Language auto-detected by YouTube
        cost: 0,
      };
    }
  } catch (error: any) {
    console.error('Error fetching transcript:', error.message);
    throw new Error('Failed to fetch transcript from YouTube');
  }

  throw new Error('No subtitles available for this video');
}
