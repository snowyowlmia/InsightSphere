# InsightSphere Backend Setup Guide

## Step-by-Step Setup Instructions

### Step 1: Create Supabase Project

1. Go to https://supabase.com
2. Click **"Start your project"** or **"New Project"**
3. Choose your organization (create one if needed)
4. Fill in project details:
   - **Name**: `insightsphere` (or your preferred name)
   - **Database Password**: Choose a strong password (save it!)
   - **Region**: Choose closest to your location
   - **Pricing Plan**: Free tier is fine for development
5. Click **"Create new project"**
6. Wait 2-3 minutes for project provisioning

### Step 2: Get Database Credentials

Once your project is ready:

1. **Get Project URL and Keys**:
   - In Supabase dashboard, go to **Settings** → **API**
   - Copy these values:
     - **Project URL** (e.g., `https://xxxxx.supabase.co`)
     - **Anon/Public key** (starts with `eyJ...`)
     - **Service Role key** (starts with `eyJ...`) - Keep this secret!

2. **Get Database Connection String**:
   - Go to **Settings** → **Database**
   - Scroll down to **Connection String** → **URI**
   - Copy the connection string (looks like: `postgresql://postgres:[YOUR-PASSWORD]@...`)
   - Replace `[YOUR-PASSWORD]` with the database password you chose in Step 1

### Step 3: Get API Keys

#### Anthropic (Claude AI)
1. Go to https://console.anthropic.com
2. Sign up or log in
3. Go to **API Keys**
4. Click **"Create Key"**
5. Copy the key (starts with `sk-ant-api03-...`)

#### OpenAI (Whisper)
1. Go to https://platform.openai.com/api-keys
2. Sign up or log in
3. Click **"Create new secret key"**
4. Copy the key (starts with `sk-...`)

#### YouTube Data API
1. Go to https://console.cloud.google.com
2. Create a new project (or select existing)
3. Enable **YouTube Data API v3**:
   - Go to **APIs & Services** → **Library**
   - Search for "YouTube Data API v3"
   - Click **Enable**
4. Create credentials:
   - Go to **APIs & Services** → **Credentials**
   - Click **"Create Credentials"** → **API Key**
   - Copy the API key (starts with `AIza...`)

### Step 4: Create .env File

```bash
cd backend
cp .env.example .env
```

Edit `.env` file with your actual credentials:

```bash
# Server Configuration
NODE_ENV=development
PORT=3000
API_BASE_URL=http://localhost:3000

# Database (Supabase PostgreSQL)
DATABASE_URL=postgresql://postgres:[YOUR-PASSWORD]@db.xxxxx.supabase.co:5432/postgres
SUPABASE_URL=https://xxxxx.supabase.co
SUPABASE_ANON_KEY=eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...
SUPABASE_SERVICE_KEY=eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...

# Redis (use local or Redis Cloud)
REDIS_URL=redis://localhost:6379

# Claude AI API
ANTHROPIC_API_KEY=sk-ant-api03-xxxxx

# OpenAI API (for Whisper transcription)
OPENAI_API_KEY=sk-xxxxx

# YouTube Data API
YOUTUBE_API_KEY=AIzaSyxxxxx

# JWT Authentication (generate with: openssl rand -base64 32)
JWT_SECRET=your-generated-secret-here
JWT_EXPIRES_IN=7d

# OAuth Providers (optional for MVP)
GOOGLE_CLIENT_ID=
GOOGLE_CLIENT_SECRET=
APPLE_CLIENT_ID=
WECHAT_APP_ID=

# Rate Limiting
RATE_LIMIT_WINDOW_MS=900000
RATE_LIMIT_MAX_REQUESTS=100

# Feature Flags
ENABLE_SUBSCRIPTIONS=false
ENABLE_AUTO_INSIGHTS=false

# Costs & Limits
FREE_TIER_FAVORITES_LIMIT=10
PREMIUM_MONTHLY_PRICE=4.99
```

**Generate JWT Secret**:
```bash
openssl rand -base64 32
```

### Step 5: Run Database Migration

1. **Open Supabase SQL Editor**:
   - Go to your Supabase project dashboard
   - Click **SQL Editor** in the left sidebar

2. **Run the migration**:
   - Open the file `migrations/001_initial_schema.sql`
   - Copy all contents (Cmd+A, Cmd+C)
   - Paste into Supabase SQL Editor
   - Click **Run** or press Cmd+Enter

3. **Verify tables were created**:
   - In Supabase dashboard, go to **Table Editor**
   - You should see these tables:
     - users
     - channels
     - sources
     - insights
     - user_favorites
     - collections
     - collection_items
     - user_subscriptions
     - user_notifications

### Step 6: Start Development Server

```bash
cd backend
npm run dev
```

Expected output:
```
🚀 Starting InsightSphere API server...
📦 Environment: development
✅ Database pool initialized
✅ Database connection successful: 2025-10-14T...
✅ Server running on port 3000
🌐 API URL: http://localhost:3000
📊 Feature flags: { subscriptions: false, autoInsights: false }
```

### Step 7: Test the Server

**Health Check**:
```bash
curl http://localhost:3000/health
```

Expected response:
```json
{
  "status": "ok",
  "timestamp": "2025-10-14T...",
  "environment": "development"
}
```

**API Info**:
```bash
curl http://localhost:3000/api
```

Expected response:
```json
{
  "name": "InsightSphere API",
  "version": "0.1.0",
  "status": "running",
  "endpoints": {
    "health": "/health",
    "auth": "/api/auth/*",
    "insights": "/api/insights/*",
    ...
  }
}
```

## Troubleshooting

### Error: "Missing required environment variable: DATABASE_URL"
- Make sure you created `.env` file in `backend/` directory
- Check that `DATABASE_URL` is set in `.env`

### Error: "Database connection failed"
- Verify your Supabase project is active
- Check the database password in `DATABASE_URL` is correct
- Test connection manually:
  ```bash
  psql "postgresql://postgres:[PASSWORD]@db.xxxxx.supabase.co:5432/postgres" -c "SELECT NOW()"
  ```

### Error: "Port 3000 already in use"
- Kill the process using port 3000:
  ```bash
  lsof -ti:3000 | xargs kill -9
  ```
- Or change the port in `.env`: `PORT=3001`

### Tables not showing in Supabase
- Make sure you ran the entire SQL migration script
- Check for errors in Supabase SQL Editor
- Try running the script again (it's idempotent with `IF NOT EXISTS`)

## Next Steps

Once the server is running successfully:

1. ✅ Backend infrastructure is ready
2. 🚀 Next: Implement YouTube transcript service
3. 🚀 Next: Integrate Claude AI for insight generation
4. 🚀 Next: Build API endpoints for insight generation

See [README.md](README.md) for development roadmap.
