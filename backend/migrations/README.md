# Database Migrations

## Running Migrations

### Option 1: Using Supabase Dashboard (Recommended for initial setup)

1. Go to your Supabase project dashboard
2. Navigate to **SQL Editor**
3. Copy and paste the contents of `001_initial_schema.sql`
4. Click **Run** to execute

### Option 2: Using psql CLI

```bash
psql $DATABASE_URL -f migrations/001_initial_schema.sql
```

### Option 3: Using migration script (coming soon)

```bash
npm run migrate
```

## Migration Files

- `001_initial_schema.sql` - Initial database schema with all tables
  - Users (multi-auth)
  - Channels (for Phase 2 subscriptions)
  - Sources (videos/podcasts with URL deduplication)
  - Insights (AI-generated content)
  - User favorites (with paywall logic)
  - Collections (curated content)
  - User subscriptions (Phase 2)
  - User notifications (Phase 2)

## Schema Design Notes

### MVP Tables (Actively Used)
- `users` - Authentication and subscription management
- `sources` - Video/podcast URLs and transcripts
- `insights` - Generated insights (3 layers)
- `user_favorites` - Favorites with 10-item limit for free tier
- `collections` + `collection_items` - Featured collections

### Phase 2 Tables (Schema Ready, Logic Disabled)
- `channels` - YouTube channels and podcast feeds
- `user_subscriptions` - Channel subscription relationships
- `user_notifications` - New content notifications

The `sources.channel_id` field is nullable in MVP and will be populated when Phase 2 launches.

## Rollback

If you need to drop all tables:

```sql
DROP TABLE IF EXISTS user_notifications CASCADE;
DROP TABLE IF EXISTS user_subscriptions CASCADE;
DROP TABLE IF EXISTS collection_items CASCADE;
DROP TABLE IF EXISTS collections CASCADE;
DROP TABLE IF EXISTS user_favorites CASCADE;
DROP TABLE IF EXISTS insights CASCADE;
DROP TABLE IF EXISTS sources CASCADE;
DROP TABLE IF EXISTS channels CASCADE;
DROP TABLE IF EXISTS users CASCADE;
DROP FUNCTION IF EXISTS update_updated_at_column CASCADE;
DROP EXTENSION IF EXISTS "uuid-ossp";
```

**Warning**: This will permanently delete all data!
