import crypto from 'crypto';

/**
 * Normalize a URL for consistent hashing
 * Handles YouTube URL variations and other edge cases
 */
export function normalizeUrl(url: string): string {
  try {
    const parsed = new URL(url);

    // YouTube URL normalization
    if (parsed.hostname.includes('youtube.com') || parsed.hostname === 'youtu.be') {
      const videoId = extractYouTubeVideoId(url);
      if (videoId) {
        return `https://www.youtube.com/watch?v=${videoId}`;
      }
    }

    // Podcast RSS normalization
    // Remove trailing slashes and convert to lowercase
    let normalized = url.toLowerCase().trim();
    if (normalized.endsWith('/')) {
      normalized = normalized.slice(0, -1);
    }

    return normalized;
  } catch (error) {
    // If URL parsing fails, return trimmed lowercase version
    return url.toLowerCase().trim();
  }
}

/**
 * Extract YouTube video ID from various URL formats
 */
export function extractYouTubeVideoId(url: string): string | null {
  try {
    const parsed = new URL(url);

    // Standard format: https://www.youtube.com/watch?v=VIDEO_ID
    if (parsed.hostname.includes('youtube.com')) {
      const videoId = parsed.searchParams.get('v');
      if (videoId) return videoId;

      // Embed format: https://www.youtube.com/embed/VIDEO_ID
      const embedMatch = parsed.pathname.match(/\/embed\/([a-zA-Z0-9_-]+)/);
      if (embedMatch) return embedMatch[1];

      // Short format: https://www.youtube.com/v/VIDEO_ID
      const vMatch = parsed.pathname.match(/\/v\/([a-zA-Z0-9_-]+)/);
      if (vMatch) return vMatch[1];
    }

    // Short URL format: https://youtu.be/VIDEO_ID
    if (parsed.hostname === 'youtu.be') {
      const videoId = parsed.pathname.slice(1); // Remove leading '/'
      if (videoId) return videoId;
    }

    return null;
  } catch (error) {
    return null;
  }
}

/**
 * Extract YouTube channel ID from URL
 */
export function extractYouTubeChannelId(url: string): string | null {
  try {
    const parsed = new URL(url);

    // Format: https://www.youtube.com/channel/CHANNEL_ID
    const channelMatch = parsed.pathname.match(/\/channel\/([a-zA-Z0-9_-]+)/);
    if (channelMatch) return channelMatch[1];

    // Format: https://www.youtube.com/@username
    const handleMatch = parsed.pathname.match(/\/@([a-zA-Z0-9_-]+)/);
    if (handleMatch) return handleMatch[1]; // Note: This is a username, not channel ID

    // Format: https://www.youtube.com/c/CustomName
    const customMatch = parsed.pathname.match(/\/c\/([a-zA-Z0-9_-]+)/);
    if (customMatch) return customMatch[1];

    // Format: https://www.youtube.com/user/USERNAME
    const userMatch = parsed.pathname.match(/\/user\/([a-zA-Z0-9_-]+)/);
    if (userMatch) return userMatch[1];

    return null;
  } catch (error) {
    return null;
  }
}

/**
 * Generate SHA-256 hash of a normalized URL
 */
export function generateUrlHash(url: string): string {
  const normalized = normalizeUrl(url);
  return crypto.createHash('sha256').update(normalized).digest('hex');
}

/**
 * Detect source type from URL
 */
export function detectSourceType(url: string): 'youtube' | 'podcast' | 'unknown' {
  try {
    const parsed = new URL(url);

    if (parsed.hostname.includes('youtube.com') || parsed.hostname === 'youtu.be') {
      return 'youtube';
    }

    // Common podcast RSS feed patterns
    if (
      url.includes('.rss') ||
      url.includes('/feed') ||
      url.includes('/podcast') ||
      parsed.hostname.includes('anchor.fm') ||
      parsed.hostname.includes('libsyn.com') ||
      parsed.hostname.includes('buzzsprout.com') ||
      parsed.hostname.includes('podbean.com')
    ) {
      return 'podcast';
    }

    return 'unknown';
  } catch (error) {
    return 'unknown';
  }
}

/**
 * Validate if a string is a valid URL
 */
export function isValidUrl(urlString: string): boolean {
  try {
    new URL(urlString);
    return true;
  } catch (error) {
    return false;
  }
}
