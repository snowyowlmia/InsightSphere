/**
 * Transcript Service Client
 * Connects to Python microservice for YouTube transcript fetching
 */

import axios from 'axios';
import { config } from '../utils/config';
import { TranscriptResult } from '../types';

const TRANSCRIPT_SERVICE_URL = 'http://localhost:8000';

interface TranscriptAPIResponse {
  text: string;
  source: 'youtube_manual' | 'youtube_auto' | 'whisper' | 'azure_speech';
  language: string;
  cost: number;
  duration_seconds?: number;
  segment_count: number;
  method: string;
  processing_time: number;
  // Video metadata
  title?: string;
  channel?: string;
  thumbnail?: string;
}

/**
 * Extract video ID from YouTube URL
 */
export function extractVideoId(url: string): string {
  const patterns = [
    /(?:v=|\/)([-\w]{11})(?:\?|&|$)/,
    /(?:embed\/)([-\w]{11})/,
    /^([-\w]{11})$/,
  ];

  for (const pattern of patterns) {
    const match = url.match(pattern);
    if (match) {
      return match[1];
    }
  }

  throw new Error(`Could not extract video ID from URL: ${url}`);
}

/**
 * Get transcript from Python microservice
 */
export async function getTranscript(
  youtubeUrl: string,
  options: {
    languages?: string[];
    enableWhisper?: boolean;
    useCache?: boolean;
  } = {}
): Promise<TranscriptResult> {
  const {
    languages = ['zh', 'zh-Hans', 'zh-Hant', 'en'],
    enableWhisper = true,
    useCache = true,
  } = options;

  try {
    console.log(`📺 Fetching transcript for URL: ${youtubeUrl}`);
    console.log(`🌐 Language priority: ${languages.join(',')}`);
    console.log(`⚙️  Options: enableWhisper=${enableWhisper}, useCache=${useCache}`);

    const response = await axios.get<TranscriptAPIResponse>(
      `${TRANSCRIPT_SERVICE_URL}/transcript/url/${encodeURIComponent(youtubeUrl)}`,
      {
        params: {
          languages: languages.join(','),
          enable_whisper: enableWhisper,
          use_cache: useCache,
        },
        timeout: 600000, // 10 minutes (handles longer videos with Whisper processing)
      }
    );

    const data = response.data;

    console.log(`✅ Transcript fetched successfully`);
    console.log(`   - Source: ${data.source}`);
    console.log(`   - Language: ${data.language}`);
    console.log(`   - Method: ${data.method}`);
    console.log(`   - Length: ${data.text.length} characters`);
    console.log(`   - Segments: ${data.segment_count}`);
    console.log(`   - Cost: $${data.cost.toFixed(4)}`);
    console.log(`   - Processing time: ${data.processing_time.toFixed(2)}s`);
    if (data.title) {
      console.log(`   - Title: ${data.title}`);
      console.log(`   - Channel: ${data.channel}`);
    }

    return {
      text: data.text,
      source: data.source,
      language: data.language,
      cost: data.cost,
      title: data.title,
      channel: data.channel,
      thumbnail: data.thumbnail,
      duration: data.duration_seconds,
    };
  } catch (error) {
    if (axios.isAxiosError(error)) {
      if (error.response?.status === 404) {
        const detail = error.response.data?.detail;
        throw new Error(
          `NO_TRANSCRIPT_AVAILABLE: ${detail?.message || 'No subtitles found for this video'}`
        );
      }
      if (error.code === 'ECONNABORTED') {
        throw new Error(
          'Transcript service timeout - Video may be too long or Whisper is processing. Please try again.'
        );
      }
      throw new Error(
        `Transcript service error: ${error.response?.data?.detail?.message || error.message}`
      );
    }
    throw error;
  }
}

/**
 * Check if transcript service is healthy
 */
export async function checkTranscriptService(): Promise<boolean> {
  try {
    const response = await axios.get(`${TRANSCRIPT_SERVICE_URL}/health`, {
      timeout: 5000,
    });
    return response.data.status === 'healthy';
  } catch (error) {
    console.error('❌ Transcript service health check failed:', error);
    return false;
  }
}
