# InsightSphere Backend API

AI-powered video/podcast content insights platform backend.

## Tech Stack

- **Runtime**: Node.js 18+
- **Language**: TypeScript
- **Framework**: Express.js
- **Database**: PostgreSQL (Supabase)
- **Cache/Queue**: Redis + BullMQ
- **AI**: Claude (Anthropic) + Whisper (OpenAI)

## Quick Start

### 1. Install Dependencies

```bash
npm install
```

### 2. Set Up Environment Variables

```bash
cp .env.example .env
# Edit .env with your actual credentials
```

Required variables:
- `DATABASE_URL` - PostgreSQL connection string
- `ANTHROPIC_API_KEY` - Claude API key
- `OPENAI_API_KEY` - OpenAI API key (for Whisper)
- `JWT_SECRET` - Secret key for JWT tokens
- `YOUTUBE_API_KEY` - YouTube Data API key

### 3. Run Database Migrations

Option 1: Using Supabase Dashboard (recommended)
1. Go to your Supabase project → SQL Editor
2. Copy contents of `migrations/001_initial_schema.sql`
3. Run the SQL script

Option 2: Using psql
```bash
psql $DATABASE_URL -f migrations/001_initial_schema.sql
```

### 4. Start Development Server

```bash
npm run dev
```

Server will start on http://localhost:3000

### 5. Verify Setup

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

## Project Structure

```
backend/
├── src/
│   ├── index.ts              # Main server file
│   ├── routes/               # API route handlers
│   │   ├── auth.ts          # Authentication endpoints
│   │   ├── insights.ts      # Insight generation
│   │   ├── sources.ts       # Source management
│   │   ├── favorites.ts     # User favorites
│   │   └── collections.ts   # Curated collections
│   ├── services/             # Business logic
│   │   ├── transcript.ts    # YouTube/Whisper transcript
│   │   ├── claude.ts        # Claude AI integration
│   │   ├── auth.ts          # OAuth providers
│   │   └── queue.ts         # BullMQ job queue
│   ├── middleware/           # Express middleware
│   │   ├── auth.ts          # JWT authentication
│   │   ├── validation.ts    # Request validation
│   │   └── error.ts         # Error handling
│   ├── utils/                # Utilities
│   │   ├── config.ts        # Environment config
│   │   ├── database.ts      # Database connection
│   │   └── hash.ts          # URL hashing utilities
│   └── types/                # TypeScript types
│       └── index.ts
├── migrations/               # SQL migrations
│   ├── 001_initial_schema.sql
│   └── README.md
├── package.json
├── tsconfig.json
└── .env.example
```

## Available Scripts

- `npm run dev` - Start development server with hot reload
- `npm run build` - Build for production
- `npm start` - Run production server
- `npm run lint` - Run ESLint
- `npm run type-check` - Check TypeScript types

## API Endpoints

### Authentication
- `POST /api/auth/apple` - Sign in with Apple
- `POST /api/auth/google` - Sign in with Google
- `POST /api/auth/wechat` - Sign in with WeChat

### Insights
- `POST /api/insights/generate` - Generate insight from URL
- `GET /api/insights/:id` - Get insight details
- `POST /api/insights/:id/favorite` - Add to favorites
- `DELETE /api/favorites/:insightId` - Remove from favorites

### Sources
- `GET /api/sources/check?url={url}` - Check if URL is cached

### Collections
- `GET /api/collections/featured` - Get featured collections
- `GET /api/collections/:id/insights` - Get collection insights

### User
- `GET /api/users/me` - Get user profile
- `GET /api/favorites` - Get user favorites

## Development Roadmap

### Phase 1: MVP (Week 1-4)
- [x] Project setup
- [x] Database schema
- [x] Basic server structure
- [ ] Authentication (simple JWT)
- [ ] YouTube transcript fetching
- [ ] Claude API integration
- [ ] Insight generation endpoint
- [ ] Favorites with paywall

### Phase 2: Subscriptions (Month 2-3)
- [ ] Channel subscription API
- [ ] Cron job for new content monitoring
- [ ] Push notifications
- [ ] iOS notification UI

### Phase 3: Recommendations (Month 4-5)
- [ ] Embedding-based similarity
- [ ] Trending channels
- [ ] Personalized feeds

## Cost Optimization

### Transcript Fetching Priority
1. YouTube manual subtitles (free, best quality)
2. YouTube auto-generated subtitles (free, good quality)
3. Whisper API (paid, $0.006/min - fallback only)

Target: 80%+ using free YouTube subtitles

### Claude API
- Model: claude-3-5-sonnet-20241022
- Cost: $3/M input tokens, $15/M output tokens
- Average per insight: ~$0.045

## Environment Variables Reference

See [.env.example](.env.example) for complete list.

## Troubleshooting

### Database Connection Failed
- Check `DATABASE_URL` is correct
- Verify Supabase project is active
- Test connection: `psql $DATABASE_URL -c "SELECT NOW()"`

### Claude API Errors
- Verify `ANTHROPIC_API_KEY` is valid
- Check account has credits
- Review rate limits

### Port Already in Use
```bash
# Kill process on port 3000
lsof -ti:3000 | xargs kill -9
```

## License

MIT
