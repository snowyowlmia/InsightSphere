/**
 * User History Service
 * Manages user viewing history with cloud sync support
 */

import { query } from '../utils/database';

export interface UserHistoryRecord {
  id: string;
  user_id: string;
  insight_id: string;
  viewed_at: Date;
  last_viewed_at: Date;
  view_count: number;
}

export interface UserHistoryWithInsight {
  id: string;
  insight_id: string;
  viewed_at: Date;
  last_viewed_at: Date;
  view_count: number;
  // Insight data
  title: string;
  tldr: string;
  layer2_insights: any;
  layer3_content: any;
  created_at: Date;
  // Source data
  source_id: string;
  source_url: string;
  source_type: string;
  video_title: string | null;
  channel_name: string | null;
  thumbnail_url: string | null;
  duration_seconds: number | null;
}

/**
 * Add or update a history record for a user viewing an insight
 */
export async function addToHistory(userId: string, insightId: string): Promise<void> {
  // Use INSERT ... ON CONFLICT to update last_viewed_at and increment view_count
  await query(`
    INSERT INTO user_history (user_id, insight_id, viewed_at, last_viewed_at, view_count)
    VALUES ($1, $2, NOW(), NOW(), 1)
    ON CONFLICT (user_id, insight_id)
    DO UPDATE SET
      last_viewed_at = NOW(),
      view_count = user_history.view_count + 1
  `, [userId, insightId]);

  console.log(`✅ Added/updated history for user ${userId}, insight ${insightId}`);
}

/**
 * Get user's viewing history with full insight data
 * Returns most recently viewed items first
 */
export async function getUserHistory(
  userId: string,
  limit: number = 100,
  offset: number = 0
): Promise<UserHistoryWithInsight[]> {
  const result = await query<UserHistoryWithInsight>(`
    SELECT
      uh.id,
      uh.insight_id,
      uh.viewed_at,
      uh.last_viewed_at,
      uh.view_count,
      -- Insight data
      i.title,
      i.tldr,
      i.layer2_insights,
      i.layer3_content,
      i.created_at,
      -- Source data
      s.id as source_id,
      s.url as source_url,
      s.source_type,
      s.title as video_title,
      s.channel_name,
      s.thumbnail_url,
      s.duration_seconds
    FROM user_history uh
    INNER JOIN insights i ON uh.insight_id = i.id
    INNER JOIN sources s ON i.source_id = s.id
    WHERE uh.user_id = $1
    ORDER BY uh.last_viewed_at DESC
    LIMIT $2 OFFSET $3
  `, [userId, limit, offset]);

  console.log(`📚 Retrieved ${result.rows.length} history items for user ${userId}`);
  return result.rows;
}

/**
 * Get user's recent history (last 7 days)
 */
export async function getRecentHistory(userId: string): Promise<UserHistoryWithInsight[]> {
  const result = await query<UserHistoryWithInsight>(`
    SELECT
      uh.id,
      uh.insight_id,
      uh.viewed_at,
      uh.last_viewed_at,
      uh.view_count,
      -- Insight data
      i.title,
      i.tldr,
      i.layer2_insights,
      i.layer3_content,
      i.created_at,
      -- Source data
      s.id as source_id,
      s.url as source_url,
      s.source_type,
      s.title as video_title,
      s.channel_name,
      s.thumbnail_url,
      s.duration_seconds
    FROM user_history uh
    INNER JOIN insights i ON uh.insight_id = i.id
    INNER JOIN sources s ON i.source_id = s.id
    WHERE uh.user_id = $1
      AND uh.last_viewed_at >= NOW() - INTERVAL '7 days'
    ORDER BY uh.last_viewed_at DESC
  `, [userId]);

  console.log(`📚 Retrieved ${result.rows.length} recent history items (7 days) for user ${userId}`);
  return result.rows;
}

/**
 * Remove a single item from history
 */
export async function removeFromHistory(userId: string, insightId: string): Promise<void> {
  const result = await query(`
    DELETE FROM user_history
    WHERE user_id = $1 AND insight_id = $2
  `, [userId, insightId]);

  console.log(`✅ Removed insight ${insightId} from history for user ${userId}`);
}

/**
 * Clear all history for a user
 */
export async function clearUserHistory(userId: string): Promise<void> {
  const result = await query(`
    DELETE FROM user_history
    WHERE user_id = $1
  `, [userId]);

  console.log(`✅ Cleared all history for user ${userId}`);
}

/**
 * Get history count for a user
 */
export async function getHistoryCount(userId: string): Promise<number> {
  const result = await query<{ count: string }>(`
    SELECT COUNT(*) as count
    FROM user_history
    WHERE user_id = $1
  `, [userId]);

  return parseInt(result.rows[0]?.count || '0', 10);
}
