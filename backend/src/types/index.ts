// User types
export interface User {
  id: string;
  email: string | null;
  wechat_openid: string | null;
  apple_id: string | null;
  google_id: string | null;
  subscription_tier: 'free' | 'premium';
  subscription_expires_at: Date | null;
  created_at: Date;
  updated_at: Date;
}

export interface UserProfile {
  id: string;
  email: string | null;
  subscriptionTier: 'free' | 'premium';
  subscriptionExpiresAt: Date | null;
  favoritesCount: number;
  favoritesLimit: number;
}

// Source types
export interface Source {
  id: string;
  url: string;
  url_hash: string;
  source_type: 'youtube' | 'podcast';
  title: string | null;
  channel_name: string | null;
  channel_id: string | null;
  duration_seconds: number | null;
  thumbnail_url: string | null;
  transcript_text: string;
  transcript_source: 'youtube_manual' | 'youtube_auto' | 'whisper' | 'azure_speech' | null;
  transcript_language: string | null;  // ISO 639-1 code: 'en', 'zh', 'ja', etc.
  whisper_cost_usd: number;
  processed_at: Date;
  created_at: Date;
}

export interface TranscriptResult {
  text: string;
  source: 'youtube_manual' | 'youtube_auto' | 'whisper' | 'azure_speech';
  language: string;  // ISO 639-1 code
  cost: number;
  // Video metadata
  title?: string;
  channel?: string;
  thumbnail?: string;
  duration?: number;  // in seconds
}

// Insight types
export interface Layer2Insight {
  icon: string;
  title: string;
  content: string;
}

export interface Layer3Section {
  title: string;
  content: string;
}

export interface Layer3Content {
  sections: Layer3Section[];
}

export interface Insight {
  id: string;
  source_id: string;
  title: string;
  tldr: string;
  layer2_insights: Layer2Insight[];
  layer3_content: Layer3Content;
  generation_status: 'processing' | 'completed' | 'failed';
  generation_cost_usd: number;
  created_at: Date;
}

export interface InsightWithSource extends Insight {
  source: Source;
}

// Channel types (Phase 2)
export interface Channel {
  id: string;
  platform: 'youtube' | 'podcast_rss' | 'spotify';
  channel_id: string;
  channel_url: string;
  channel_name: string;
  channel_avatar_url: string | null;
  channel_description: string | null;
  subscriber_count: number;
  last_checked_at: Date | null;
  check_interval_hours: number;
  is_active: boolean;
  created_at: Date;
  updated_at: Date;
}

// Collection types
export interface Collection {
  id: string;
  name: string;
  name_zh: string | null;
  description: string | null;
  category: string | null;
  is_featured: boolean;
  sort_order: number;
  created_at: Date;
}

export interface CollectionWithInsights extends Collection {
  insights: InsightWithSource[];
  insightCount: number;
}

// API request/response types
export interface GenerateInsightRequest {
  url: string;
}

export interface GenerateInsightResponse {
  insightId: string;
  status: 'cached' | 'processing';
  estimatedTime?: number; // seconds
}

export interface CheckSourceRequest {
  url: string;
}

export interface CheckSourceResponse {
  exists: boolean;
  sourceId?: string;
  insightId?: string;
}

export interface FavoriteInsightResponse {
  success: boolean;
  error?: 'FAVORITES_LIMIT_REACHED';
  currentCount: number;
  limit: number;
}

// Authentication types
export interface AuthRequest {
  identityToken?: string; // Apple
  idToken?: string; // Google
  code?: string; // WeChat
  user?: {
    email?: string;
    name?: string;
  };
}

export interface AuthResponse {
  userId: string;
  token: string;
  subscription: {
    tier: 'free' | 'premium';
    expiresAt: Date | null;
  };
}

export interface JWTPayload {
  userId: string;
  email?: string;
  iat?: number;
  exp?: number;
}

// Error types
export interface ApiError {
  error: string;
  message: string;
  statusCode: number;
}
