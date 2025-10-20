/**
 * URL Validator
 * 验证和解析YouTube和Podcast RSS链接
 */

export interface ValidationResult {
  isValid: boolean;
  type?: 'youtube' | 'podcast_rss' | 'spotify' | 'apple_podcasts';
  error?: string;
  metadata?: {
    videoId?: string;
    feedUrl?: string;
    platform?: string;
  };
}

/**
 * 验证YouTube URL
 */
function validateYouTubeUrl(url: string): ValidationResult {
  try {
    const urlObj = new URL(url);

    // 支持的YouTube域名
    const validDomains = [
      'youtube.com',
      'www.youtube.com',
      'm.youtube.com',
      'youtu.be',
      'youtube-nocookie.com'
    ];

    const hostname = urlObj.hostname.toLowerCase();
    const isYouTubeDomain = validDomains.some(domain => hostname.includes(domain));

    if (!isYouTubeDomain) {
      return { isValid: false, error: 'Not a YouTube URL' };
    }

    // 提取Video ID
    let videoId: string | null = null;

    // 格式1: youtube.com/watch?v=VIDEO_ID
    if (urlObj.pathname === '/watch') {
      videoId = urlObj.searchParams.get('v');
    }

    // 格式2: youtu.be/VIDEO_ID
    else if (hostname === 'youtu.be') {
      videoId = urlObj.pathname.slice(1); // 去掉开头的 /
    }

    // 格式3: youtube.com/embed/VIDEO_ID
    else if (urlObj.pathname.startsWith('/embed/')) {
      videoId = urlObj.pathname.split('/embed/')[1];
    }

    // 格式4: youtube.com/v/VIDEO_ID
    else if (urlObj.pathname.startsWith('/v/')) {
      videoId = urlObj.pathname.split('/v/')[1];
    }

    // 格式5: youtube.com/shorts/VIDEO_ID
    else if (urlObj.pathname.startsWith('/shorts/')) {
      videoId = urlObj.pathname.split('/shorts/')[1];
    }

    // 清理videoId（移除查询参数和片段）
    if (videoId) {
      videoId = videoId.split('?')[0].split('&')[0].split('#')[0];
    }

    if (!videoId || videoId.length !== 11) {
      return {
        isValid: false,
        error: '无法从URL中提取有效的YouTube视频ID'
      };
    }

    return {
      isValid: true,
      type: 'youtube',
      metadata: {
        videoId,
        platform: 'youtube'
      }
    };
  } catch (error) {
    return {
      isValid: false,
      error: 'Invalid URL format'
    };
  }
}

/**
 * 验证Podcast RSS URL
 */
function validatePodcastRssUrl(url: string): ValidationResult {
  try {
    const urlObj = new URL(url);

    // RSS feed通常是XML文件
    const isRssFeed =
      url.includes('rss') ||
      url.includes('feed') ||
      url.includes('.xml') ||
      url.endsWith('/podcast');

    if (isRssFeed) {
      return {
        isValid: true,
        type: 'podcast_rss',
        metadata: {
          feedUrl: url,
          platform: 'podcast_rss'
        }
      };
    }

    return {
      isValid: false,
      error: 'Not a valid RSS feed URL'
    };
  } catch (error) {
    return {
      isValid: false,
      error: 'Invalid URL format'
    };
  }
}

/**
 * 验证Spotify Podcast URL
 */
function validateSpotifyUrl(url: string): ValidationResult {
  try {
    const urlObj = new URL(url);

    if (urlObj.hostname.includes('spotify.com')) {
      // Spotify podcast或episode链接
      if (url.includes('/show/') || url.includes('/episode/')) {
        return {
          isValid: true,
          type: 'spotify',
          metadata: {
            feedUrl: url,
            platform: 'spotify'
          }
        };
      }
    }

    return {
      isValid: false,
      error: 'Not a valid Spotify podcast URL'
    };
  } catch (error) {
    return {
      isValid: false,
      error: 'Invalid URL format'
    };
  }
}

/**
 * 验证Apple Podcasts URL
 */
function validateApplePodcastsUrl(url: string): ValidationResult {
  try {
    const urlObj = new URL(url);

    if (urlObj.hostname.includes('podcasts.apple.com')) {
      return {
        isValid: true,
        type: 'apple_podcasts',
        metadata: {
          feedUrl: url,
          platform: 'apple_podcasts'
        }
      };
    }

    return {
      isValid: false,
      error: 'Not a valid Apple Podcasts URL'
    };
  } catch (error) {
    return {
      isValid: false,
      error: 'Invalid URL format'
    };
  }
}

/**
 * 主验证函数 - 自动检测URL类型
 */
export function validateContentUrl(url: string): ValidationResult {
  // 基本格式检查
  if (!url || typeof url !== 'string') {
    return {
      isValid: false,
      error: '请提供有效的URL'
    };
  }

  const trimmedUrl = url.trim();

  // 检查是否以http/https开头
  if (!trimmedUrl.startsWith('http://') && !trimmedUrl.startsWith('https://')) {
    return {
      isValid: false,
      error: 'URL必须以 http:// 或 https:// 开头'
    };
  }

  // 依次尝试各种类型

  // 1. YouTube
  const youtubeResult = validateYouTubeUrl(trimmedUrl);
  if (youtubeResult.isValid) {
    return youtubeResult;
  }

  // 2. Spotify
  const spotifyResult = validateSpotifyUrl(trimmedUrl);
  if (spotifyResult.isValid) {
    return spotifyResult;
  }

  // 3. Apple Podcasts
  const applePodcastsResult = validateApplePodcastsUrl(trimmedUrl);
  if (applePodcastsResult.isValid) {
    return applePodcastsResult;
  }

  // 4. 通用RSS feed
  const rssResult = validatePodcastRssUrl(trimmedUrl);
  if (rssResult.isValid) {
    return rssResult;
  }

  // 都不匹配
  return {
    isValid: false,
    error: '不支持的URL格式。目前支持：YouTube视频、Podcast RSS feed、Spotify Podcast、Apple Podcasts'
  };
}

/**
 * 从YouTube URL提取Video ID（独立函数）
 */
export function extractYouTubeVideoId(url: string): string | null {
  const result = validateYouTubeUrl(url);
  return result.isValid ? result.metadata?.videoId || null : null;
}

/**
 * 标准化URL（统一格式）
 */
export function normalizeUrl(url: string): string {
  const result = validateContentUrl(url);

  if (!result.isValid) {
    return url; // 如果无效，返回原URL
  }

  // YouTube标准化为 https://www.youtube.com/watch?v=VIDEO_ID
  if (result.type === 'youtube' && result.metadata?.videoId) {
    return `https://www.youtube.com/watch?v=${result.metadata.videoId}`;
  }

  // 其他类型返回原URL（小写并去除尾部斜杠）
  return url.toLowerCase().trim().replace(/\/$/, '');
}
