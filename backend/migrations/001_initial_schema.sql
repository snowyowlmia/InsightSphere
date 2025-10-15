-- InsightSphere Initial Database Schema
-- Generated: 2025-10-14
-- Description: Complete schema including MVP tables and Phase 2 channel subscription structure

-- Enable UUID extension
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- Users table (multi-auth support)
CREATE TABLE users (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  email TEXT UNIQUE,
  wechat_openid TEXT UNIQUE,
  apple_id TEXT UNIQUE,
  google_id TEXT UNIQUE,
  subscription_tier VARCHAR(20) DEFAULT 'free',
  subscription_expires_at TIMESTAMP,
  created_at TIMESTAMP DEFAULT NOW(),
  updated_at TIMESTAMP DEFAULT NOW()
);

CREATE INDEX idx_users_email ON users(email);
CREATE INDEX idx_users_subscription_tier ON users(subscription_tier);

-- Channels table (for future subscription feature, Phase 2)
CREATE TABLE channels (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  platform VARCHAR(20) NOT NULL,  -- 'youtube' | 'podcast_rss' | 'spotify'
  channel_id TEXT UNIQUE NOT NULL,  -- YouTube channel ID or RSS feed URL hash
  channel_url TEXT NOT NULL,  -- https://www.youtube.com/@lexfridman
  channel_name TEXT NOT NULL,
  channel_avatar_url TEXT,
  channel_description TEXT,
  subscriber_count INT DEFAULT 0,  -- Platform subscriber count (optional)

  -- Crawling status (for Phase 2 auto-monitoring)
  last_checked_at TIMESTAMP,
  check_interval_hours INT DEFAULT 24,  -- How often to check for new content
  is_active BOOLEAN DEFAULT true,  -- Whether to continue monitoring

  created_at TIMESTAMP DEFAULT NOW(),
  updated_at TIMESTAMP DEFAULT NOW()
);

CREATE INDEX idx_channels_platform_channel_id ON channels(platform, channel_id);
CREATE INDEX idx_channels_last_checked ON channels(last_checked_at) WHERE is_active = true;

-- Sources table (URL deduplication via hash)
CREATE TABLE sources (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  url TEXT UNIQUE NOT NULL,
  url_hash TEXT UNIQUE NOT NULL,  -- SHA-256 for fast lookup
  source_type VARCHAR(20) NOT NULL,  -- 'youtube' | 'podcast'
  title TEXT,
  channel_name TEXT,
  channel_id UUID REFERENCES channels(id),  -- Link to channels table (nullable for MVP)
  duration_seconds INT,
  thumbnail_url TEXT,
  transcript_text TEXT NOT NULL,
  transcript_source VARCHAR(20),  -- 'youtube_manual' | 'youtube_auto' | 'whisper'
  transcript_language VARCHAR(10),  -- ISO 639-1 language code: 'en', 'zh', 'ja', etc.
  whisper_cost_usd DECIMAL(10,4) DEFAULT 0,
  processed_at TIMESTAMP DEFAULT NOW(),
  created_at TIMESTAMP DEFAULT NOW()
);

CREATE INDEX idx_sources_url_hash ON sources(url_hash);
CREATE INDEX idx_sources_channel_id ON sources(channel_id);
CREATE INDEX idx_sources_created_at ON sources(created_at DESC);

-- Insights table
CREATE TABLE insights (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  source_id UUID NOT NULL REFERENCES sources(id) ON DELETE CASCADE,
  title TEXT NOT NULL,
  tldr TEXT NOT NULL,
  layer2_insights JSONB NOT NULL,  -- Array of {icon, title, content}
  layer3_content JSONB NOT NULL,   -- Full structured analysis
  generation_status VARCHAR(20) DEFAULT 'completed',  -- 'processing' | 'completed' | 'failed'
  generation_cost_usd DECIMAL(10,4) DEFAULT 0,
  created_at TIMESTAMP DEFAULT NOW(),
  UNIQUE(source_id)
);

CREATE INDEX idx_insights_source_id ON insights(source_id);
CREATE INDEX idx_insights_generation_status ON insights(generation_status);
CREATE INDEX idx_insights_created_at ON insights(created_at DESC);

-- User favorites (paywall enforcement)
CREATE TABLE user_favorites (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  insight_id UUID NOT NULL REFERENCES insights(id) ON DELETE CASCADE,
  created_at TIMESTAMP DEFAULT NOW(),
  UNIQUE(user_id, insight_id)
);

CREATE INDEX idx_user_favorites_user_id ON user_favorites(user_id);
CREATE INDEX idx_user_favorites_created_at ON user_favorites(created_at DESC);

-- Collections (curated content)
CREATE TABLE collections (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  name TEXT NOT NULL,
  name_zh TEXT,
  description TEXT,
  category VARCHAR(50),
  is_featured BOOLEAN DEFAULT false,
  sort_order INT DEFAULT 0,
  created_at TIMESTAMP DEFAULT NOW()
);

CREATE INDEX idx_collections_is_featured ON collections(is_featured, sort_order);

-- Collection items
CREATE TABLE collection_items (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  collection_id UUID NOT NULL REFERENCES collections(id) ON DELETE CASCADE,
  insight_id UUID NOT NULL REFERENCES insights(id) ON DELETE CASCADE,
  sort_order INT DEFAULT 0,
  created_at TIMESTAMP DEFAULT NOW(),
  UNIQUE(collection_id, insight_id)
);

CREATE INDEX idx_collection_items_collection_id ON collection_items(collection_id, sort_order);

-- User subscriptions (Phase 2 feature)
CREATE TABLE user_subscriptions (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  channel_id UUID NOT NULL REFERENCES channels(id) ON DELETE CASCADE,

  -- Subscription preferences
  notify_on_new_content BOOLEAN DEFAULT true,
  auto_generate_insights BOOLEAN DEFAULT false,  -- Auto-generate insights (may incur costs)

  subscribed_at TIMESTAMP DEFAULT NOW(),
  last_notified_at TIMESTAMP,

  UNIQUE(user_id, channel_id)
);

CREATE INDEX idx_user_subscriptions_user_id ON user_subscriptions(user_id);
CREATE INDEX idx_user_subscriptions_channel_id ON user_subscriptions(channel_id);

-- User notifications (Phase 2 feature)
CREATE TABLE user_notifications (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  source_id UUID NOT NULL REFERENCES sources(id) ON DELETE CASCADE,
  channel_id UUID NOT NULL REFERENCES channels(id) ON DELETE CASCADE,

  notification_type VARCHAR(20) DEFAULT 'new_video',  -- 'new_video' | 'insight_ready'
  title TEXT NOT NULL,
  message TEXT,
  thumbnail_url TEXT,

  is_read BOOLEAN DEFAULT false,
  read_at TIMESTAMP,
  created_at TIMESTAMP DEFAULT NOW()
);

CREATE INDEX idx_user_notifications_user_id_unread ON user_notifications(user_id, is_read);
CREATE INDEX idx_user_notifications_created_at ON user_notifications(created_at DESC);

-- Function to update updated_at timestamp
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = NOW();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Triggers for automatic updated_at
CREATE TRIGGER update_users_updated_at BEFORE UPDATE ON users
  FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_channels_updated_at BEFORE UPDATE ON channels
  FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
