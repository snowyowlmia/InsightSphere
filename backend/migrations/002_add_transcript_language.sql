-- Add transcript_language field to sources table
-- Migration 002: Multi-language support
-- Date: 2025-10-15

ALTER TABLE sources
ADD COLUMN IF NOT EXISTS transcript_language VARCHAR(10);

-- Add comment for documentation
COMMENT ON COLUMN sources.transcript_language IS 'ISO 639-1 language code of the transcript (en, zh, ja, es, etc.)';

-- Create index for language-based queries (useful for analytics)
CREATE INDEX IF NOT EXISTS idx_sources_transcript_language ON sources(transcript_language);
