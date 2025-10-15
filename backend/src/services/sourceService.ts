/**
 * Source Service
 * Handles storage and retrieval of video/podcast source metadata and transcripts
 */

import { query } from '../utils/database';
import { generateUrlHash, normalizeUrl, detectSourceType } from '../utils/hash';

export interface Source {
  id: string;
  url: string;
  url_hash: string;
  source_type: 'youtube' | 'podcast';
  title?: string;
  channel_name?: string;
  duration_seconds?: number;
  thumbnail_url?: string;
  transcript_text: string;
  transcript_source: 'youtube_manual' | 'youtube_auto' | 'whisper' | 'azure_speech';
  whisper_cost_usd: number;
  processed_at: Date;
  created_at: Date;
}

export interface CreateSourceParams {
  url: string;
  transcriptText: string;
  transcriptSource: 'youtube_manual' | 'youtube_auto' | 'whisper' | 'azure_speech';
  durationSeconds?: number;
  cost: number;
  title?: string;
  channelName?: string;
  thumbnailUrl?: string;
}

/**
 * Check if a source already exists by URL
 */
export async function findSourceByUrl(url: string): Promise<Source | null> {
  const urlHash = generateUrlHash(url);

  const result = await query<Source>(
    `SELECT * FROM sources WHERE url_hash = $1 LIMIT 1`,
    [urlHash]
  );

  return result.rows.length > 0 ? result.rows[0] : null;
}

/**
 * Get source by ID
 */
export async function getSourceById(sourceId: string): Promise<Source | null> {
  const result = await query<Source>(
    `SELECT * FROM sources WHERE id = $1`,
    [sourceId]
  );

  return result.rows.length > 0 ? result.rows[0] : null;
}

/**
 * Store a new source or update if already exists
 * Returns the source ID
 */
export async function storeSource(params: CreateSourceParams): Promise<string> {
  const {
    url,
    transcriptText,
    transcriptSource,
    durationSeconds,
    cost,
    title,
    channelName,
    thumbnailUrl,
  } = params;

  const urlHash = generateUrlHash(url);
  const normalizedUrl = normalizeUrl(url);
  const sourceType = detectSourceType(url);

  console.log(`💾 Storing source in database...`);
  console.log(`   - URL hash: ${urlHash.substring(0, 16)}...`);
  console.log(`   - Source type: ${sourceType}`);
  console.log(`   - Transcript source: ${transcriptSource}`);

  // Use ON CONFLICT to update if URL already exists
  const result = await query<{ id: string }>(
    `INSERT INTO sources (
      url,
      url_hash,
      source_type,
      transcript_text,
      transcript_source,
      whisper_cost_usd,
      duration_seconds,
      title,
      channel_name,
      thumbnail_url
    ) VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9, $10)
    ON CONFLICT (url_hash)
    DO UPDATE SET
      transcript_text = EXCLUDED.transcript_text,
      transcript_source = EXCLUDED.transcript_source,
      whisper_cost_usd = EXCLUDED.whisper_cost_usd,
      duration_seconds = EXCLUDED.duration_seconds,
      title = COALESCE(EXCLUDED.title, sources.title),
      channel_name = COALESCE(EXCLUDED.channel_name, sources.channel_name),
      thumbnail_url = COALESCE(EXCLUDED.thumbnail_url, sources.thumbnail_url),
      processed_at = NOW()
    RETURNING id`,
    [
      normalizedUrl,
      urlHash,
      sourceType,
      transcriptText,
      transcriptSource,
      cost,
      durationSeconds || null,
      title || null,
      channelName || null,
      thumbnailUrl || null,
    ]
  );

  const sourceId = result.rows[0].id;
  console.log(`✅ Source stored successfully (ID: ${sourceId.substring(0, 8)}...)`);

  return sourceId;
}

/**
 * Get all sources (for admin/debugging)
 */
export async function getAllSources(limit: number = 50): Promise<Source[]> {
  const result = await query<Source>(
    `SELECT * FROM sources ORDER BY created_at DESC LIMIT $1`,
    [limit]
  );

  return result.rows;
}

/**
 * Get sources by type
 */
export async function getSourcesByType(
  sourceType: 'youtube' | 'podcast',
  limit: number = 50
): Promise<Source[]> {
  const result = await query<Source>(
    `SELECT * FROM sources
     WHERE source_type = $1
     ORDER BY created_at DESC
     LIMIT $2`,
    [sourceType, limit]
  );

  return result.rows;
}

/**
 * Get database statistics
 */
export async function getSourceStats(): Promise<{
  totalSources: number;
  youtubeCount: number;
  podcastCount: number;
  totalCost: number;
  whisperCount: number;
  azureSpeechCount: number;
}> {
  const result = await query<{
    total_sources: string;
    youtube_count: string;
    podcast_count: string;
    total_cost: string;
    whisper_count: string;
    azure_speech_count: string;
  }>(
    `SELECT
      COUNT(*) as total_sources,
      COUNT(*) FILTER (WHERE source_type = 'youtube') as youtube_count,
      COUNT(*) FILTER (WHERE source_type = 'podcast') as podcast_count,
      COALESCE(SUM(whisper_cost_usd), 0) as total_cost,
      COUNT(*) FILTER (WHERE transcript_source = 'whisper') as whisper_count,
      COUNT(*) FILTER (WHERE transcript_source = 'azure_speech') as azure_speech_count
    FROM sources`
  );

  const row = result.rows[0];

  return {
    totalSources: parseInt(row.total_sources),
    youtubeCount: parseInt(row.youtube_count),
    podcastCount: parseInt(row.podcast_count),
    totalCost: parseFloat(row.total_cost),
    whisperCount: parseInt(row.whisper_count),
    azureSpeechCount: parseInt(row.azure_speech_count),
  };
}
