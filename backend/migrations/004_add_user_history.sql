-- Add user_history table for cloud-based history tracking
-- Each user will have their own isolated viewing history

CREATE TABLE IF NOT EXISTS user_history (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  insight_id UUID NOT NULL REFERENCES insights(id) ON DELETE CASCADE,

  -- Viewing metadata
  viewed_at TIMESTAMP DEFAULT NOW(),
  last_viewed_at TIMESTAMP DEFAULT NOW(),
  view_count INT DEFAULT 1,

  -- Unique constraint: one history record per user-insight pair
  UNIQUE(user_id, insight_id)
);

-- Indexes for fast queries
CREATE INDEX IF NOT EXISTS idx_user_history_user_id ON user_history(user_id);
CREATE INDEX IF NOT EXISTS idx_user_history_last_viewed ON user_history(user_id, last_viewed_at DESC);
CREATE INDEX IF NOT EXISTS idx_user_history_insight_id ON user_history(insight_id);

-- Comments
COMMENT ON TABLE user_history IS 'User viewing history with cloud sync support';
COMMENT ON COLUMN user_history.view_count IS 'Number of times user viewed this insight (for analytics)';
COMMENT ON COLUMN user_history.last_viewed_at IS 'Most recent view timestamp (for sorting history)';
