/**
 * User Service
 * MVP: Simple user creation and management
 * Phase 2: Full authentication with Apple/Google/WeChat
 */

import { query } from '../utils/database';
import { User, UserProfile } from '../types';

/**
 * Get or create a user by ID
 * MVP: Simple user management for testing
 */
export async function getOrCreateUser(userId: string): Promise<User> {
  // Check if user exists
  const existing = await query<User>(`
    SELECT * FROM users WHERE id = $1
  `, [userId]);

  if (existing.rows.length > 0) {
    return existing.rows[0];
  }

  // Create new user
  const result = await query<User>(`
    INSERT INTO users (id, subscription_tier)
    VALUES ($1, 'free')
    RETURNING *
  `, [userId]);

  console.log(`✅ Created new user: ${userId}`);
  return result.rows[0];
}

/**
 * Get user profile with favorites count
 */
export async function getUserProfile(userId: string): Promise<UserProfile | null> {
  const result = await query<any>(`
    SELECT
      u.id,
      u.email,
      u.subscription_tier,
      u.subscription_expires_at,
      COUNT(uf.id) as favorites_count
    FROM users u
    LEFT JOIN user_favorites uf ON u.id = uf.user_id
    WHERE u.id = $1
    GROUP BY u.id
  `, [userId]);

  if (result.rows.length === 0) {
    return null;
  }

  const row = result.rows[0];
  const favoritesLimit = row.subscription_tier === 'premium' ? 999999 : 10;

  return {
    id: row.id,
    email: row.email,
    subscriptionTier: row.subscription_tier,
    subscriptionExpiresAt: row.subscription_expires_at,
    favoritesCount: parseInt(row.favorites_count, 10),
    favoritesLimit: favoritesLimit,
  };
}

/**
 * Create a test user (for development)
 */
export async function createTestUser(email?: string): Promise<User> {
  const result = await query<User>(`
    INSERT INTO users (email, subscription_tier)
    VALUES ($1, 'free')
    RETURNING *
  `, [email || null]);

  console.log(`✅ Created test user: ${result.rows[0].id}`);
  return result.rows[0];
}
