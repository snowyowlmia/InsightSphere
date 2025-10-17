-- Create insights table
-- Stores Claude-generated insights with 3-layer progressive disclosure structure

CREATE TABLE IF NOT EXISTS insights (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  source_id UUID NOT NULL REFERENCES sources(id) ON DELETE CASCADE,

  -- Layer 1: Title + TLDR
  title TEXT NOT NULL,
  category TEXT,
  tldr TEXT NOT NULL,

  -- Layer 2: Core Insights (4-6 items)
  layer2_insights JSONB NOT NULL,  -- Array of {icon, title, content}

  -- Layer 3: Deep Dive (800-1200 words)
  layer3_content JSONB NOT NULL,   -- {sections: Array<{title, content}>}

  -- Generation metadata
  generation_status VARCHAR(20) DEFAULT 'completed',  -- 'processing' | 'completed' | 'failed'
  generation_cost_usd DECIMAL(10,4) DEFAULT 0,
  generation_duration_seconds INT,

  -- Timestamps
  created_at TIMESTAMP DEFAULT NOW(),
  updated_at TIMESTAMP DEFAULT NOW(),

  -- One insight per source
  UNIQUE(source_id)
);

-- Index for fast lookups
CREATE INDEX IF NOT EXISTS idx_insights_source_id ON insights(source_id);
CREATE INDEX IF NOT EXISTS idx_insights_created_at ON insights(created_at DESC);

-- Add comment
COMMENT ON TABLE insights IS 'Claude-generated 3-layer progressive disclosure insights';
COMMENT ON COLUMN insights.layer2_insights IS 'Array of 4-6 core insights: [{icon, title, content}]';
COMMENT ON COLUMN insights.layer3_content IS 'Deep dive sections: {sections: [{title, content}]}';
