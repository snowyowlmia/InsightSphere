import express, { Application, Request, Response, NextFunction } from 'express';
import cors from 'cors';
import helmet from 'helmet';
import rateLimit from 'express-rate-limit';
import { config } from './utils/config';
import { initDatabase, testConnection, closeDatabase, query } from './utils/database';
import { ApiError } from './types';
import { getTranscript, checkTranscriptService } from './services/transcriptService';
import { storeSource, findSourceByUrl, getSourceStats } from './services/sourceService';
import { validateContentUrl, normalizeUrl } from './utils/urlValidator';
import { generateInsightFromTranscript, calculateClaudeCost } from './services/claudeService';
import { authenticateUser, optionalAuth } from './middleware/auth';
import { getOrCreateUser, getUserProfile, createTestUser } from './services/userService';
import {
  addToHistory,
  getUserHistory,
  getRecentHistory,
  removeFromHistory,
  clearUserHistory,
  getHistoryCount,
} from './services/userHistoryService';
import {
  generateToken,
  verifyAppleToken,
  verifyGoogleToken,
} from './services/authService';

const app: Application = express();

// ==========================================
// HELPER FUNCTIONS
// ==========================================

/**
 * Normalize layer2_insights to use consistent "emoji" field
 * (Handles backward compatibility with old "icon" field)
 */
function normalizeLayer2Insights(insights: any[]): any[] {
  return insights.map(insight => {
    // If using old "icon" field, convert to "emoji"
    if (insight.icon && !insight.emoji) {
      return {
        emoji: insight.icon,
        title: insight.title,
        content: insight.content
      };
    }
    // Already using "emoji" field or has both
    return insight;
  });
}

// Middleware
app.use(helmet()); // Security headers
app.use(cors()); // CORS
app.use(express.json({ limit: '10mb' })); // JSON body parser
app.use(express.urlencoded({ extended: true })); // URL-encoded body parser

// Rate limiting
const limiter = rateLimit({
  windowMs: config.rateLimitWindowMs,
  max: config.rateLimitMaxRequests,
  message: 'Too many requests from this IP, please try again later.',
  standardHeaders: true,
  legacyHeaders: false,
});
app.use('/api/', limiter);

// Health check endpoint
app.get('/health', async (req: Request, res: Response) => {
  const transcriptServiceHealthy = await checkTranscriptService();

  res.json({
    status: 'ok',
    timestamp: new Date().toISOString(),
    environment: config.nodeEnv,
    services: {
      database: true, // Will be true if we reach here
      transcriptService: transcriptServiceHealthy,
    },
  });
});

// API routes
app.get('/api', (req: Request, res: Response) => {
  res.json({
    name: 'InsightSphere API',
    version: '0.1.0',
    status: 'running',
    endpoints: {
      health: '/health',
      auth: '/api/auth/*',
      insights: '/api/insights/*',
      sources: '/api/sources/*',
      favorites: '/api/favorites',
      collections: '/api/collections/*',
      users: '/api/users/*',
    },
  });
});

// Test endpoint for transcript fetching
app.get('/api/test/transcript', async (req: Request, res: Response, next: NextFunction) => {
  try {
    const { url } = req.query;

    if (!url || typeof url !== 'string') {
      return res.status(400).json({
        error: 'Missing URL parameter',
        message: 'Please provide a YouTube URL as ?url=...',
      });
    }

    console.log(`\n🔍 Testing transcript fetch for: ${url}`);

    const result = await getTranscript(url);

    res.json({
      success: true,
      data: {
        ...result,
        textPreview: result.text.substring(0, 500) + '...',
        textLength: result.text.length,
      },
    });
  } catch (error) {
    next(error);
  }
});

// End-to-end: Check if source exists (cache check)
app.get('/api/sources/check', async (req: Request, res: Response, next: NextFunction) => {
  try {
    const { url } = req.query;

    if (!url || typeof url !== 'string') {
      return res.status(400).json({
        error: 'Missing URL parameter',
        message: 'Please provide a URL as ?url=...',
      });
    }

    const existingSource = await findSourceByUrl(url);

    if (existingSource) {
      res.json({
        exists: true,
        sourceId: existingSource.id,
        transcriptSource: existingSource.transcript_source,
        cached: true,
      });
    } else {
      res.json({
        exists: false,
        cached: false,
      });
    }
  } catch (error) {
    next(error);
  }
});

// Helper function: Extract YouTube video ID from URL
function extractVideoId(url: string): string | null {
  const patterns = [
    /(?:youtube\.com\/watch\?v=|youtu\.be\/)([a-zA-Z0-9_-]{11})/,
    /youtube\.com\/embed\/([a-zA-Z0-9_-]{11})/,
  ];

  for (const pattern of patterns) {
    const match = url.match(pattern);
    if (match) return match[1];
  }

  return null;
}

// Helper function: Get video metadata from YouTube (mock for now)
async function getVideoMetadata(videoId: string) {
  // TODO: Implement YouTube Data API v3 integration
  // For now, return mock data
  return {
    title: `Video ${videoId}`,
    channelName: 'Unknown Channel',
    thumbnailUrl: `https://img.youtube.com/vi/${videoId}/maxresdefault.jpg`,
    durationSeconds: 0,
  };
}

// End-to-end: Process video URL → Transcript → Insight Generation → Database
app.post('/api/insights/generate', async (req: Request, res: Response, next: NextFunction) => {
  const startTime = Date.now();

  try {
    const { url } = req.body;

    if (!url || typeof url !== 'string') {
      return res.status(400).json({
        error: 'Missing URL',
        message: 'Please provide a video URL in the request body',
      });
    }

    // Validate URL format and type
    console.log(`\n🔍 Validating URL: ${url}`);
    const validationResult = validateContentUrl(url);

    if (!validationResult.isValid) {
      console.log(`❌ Invalid URL: ${validationResult.error}`);
      return res.status(400).json({
        error: 'Invalid URL',
        message: validationResult.error,
        supportedFormats: [
          'YouTube videos (youtube.com, youtu.be)',
          'YouTube Shorts',
          'Podcast RSS feeds',
          'Spotify Podcasts',
          'Apple Podcasts',
        ],
      });
    }

    console.log(`✅ URL validated: ${validationResult.type}`);
    console.log(`\n🚀 Processing ${validationResult.type} URL: ${url}`);

    // Step 1: Check if we already have this source
    const existingSource = await findSourceByUrl(url);

    let sourceId: string;
    let transcriptText: string;
    let transcriptSource: 'youtube_manual' | 'youtube_auto' | 'whisper' | 'azure_speech' = 'youtube_auto'; // Default
    let transcriptCost: number = 0;
    let transcriptLanguage: string | undefined;
    let videoTitle: string | undefined;
    let channelName: string | undefined;
    let thumbnailUrl: string | undefined;

    if (existingSource) {
      console.log(`✅ Source already exists (cached)`);
      sourceId = existingSource.id;
      transcriptText = existingSource.transcript_text;
      transcriptSource = existingSource.transcript_source || 'youtube_auto'; // Default fallback
      transcriptCost = Number(existingSource.whisper_cost_usd) || 0;
      videoTitle = existingSource.title || undefined;
      channelName = existingSource.channel_name || undefined;
      thumbnailUrl = existingSource.thumbnail_url || undefined;

      // Check if insight already exists for this source
      const existingInsightQuery = await query(
        'SELECT * FROM insights WHERE source_id = $1',
        [sourceId]
      );

      if (existingInsightQuery.rows.length > 0) {
        const insight = existingInsightQuery.rows[0];
        console.log(`✅ Insight already exists (cached)`);

        return res.json({
          success: true,
          cached: true,
          sourceId,
          insightId: insight.id,
          transcript: {
            length: transcriptText.length,
            source: transcriptSource,
            cost: transcriptCost,
          },
          insight: {
            id: insight.id,
            title: insight.title,
            category: insight.category,
            tldr: insight.tldr,
            layer2Insights: normalizeLayer2Insights(insight.layer2_insights),
            layer3Content: insight.layer3_content,
            generationCost: Number(insight.generation_cost_usd) || 0,
          },
          source: {
            title: videoTitle,
            channel_name: channelName,
            thumbnail_url: existingSource.thumbnail_url,
          },
          message: 'Insight already exists in database (cached)',
        });
      }
    } else {
      // Step 2: Fetch transcript from service
      console.log(`⏳ Fetching transcript from service...`);
      const transcriptResult = await getTranscript(url, {
        enableWhisper: true,
        useCache: true,
      });

      transcriptText = transcriptResult.text;
      transcriptSource = transcriptResult.source;
      transcriptCost = transcriptResult.cost;
      transcriptLanguage = transcriptResult.language;

      // Extract metadata from transcript result (now returned by Python service)
      videoTitle = transcriptResult.title;
      channelName = transcriptResult.channel;
      thumbnailUrl = transcriptResult.thumbnail;

      // Step 3: Store transcript in database
      console.log(`💾 Storing transcript in database...`);
      sourceId = await storeSource({
        url,
        transcriptText,
        transcriptSource,
        cost: transcriptCost,
        title: videoTitle,
        channelName: channelName,
        thumbnailUrl: thumbnailUrl,
      });
    }

    // Step 4: Generate insight using Claude
    console.log(`🤖 Generating insight with Claude AI...`);
    const insightResult = await generateInsightFromTranscript(
      transcriptText,
      videoTitle,
      channelName
    );

    // Step 5: Store insight in database
    console.log(`💾 Storing insight in database...`);
    const claudeCost = calculateClaudeCost(
      insightResult.usage.input_tokens,
      insightResult.usage.output_tokens
    );

    const generationDuration = Math.floor((Date.now() - startTime) / 1000);

    const insightQuery = await query(
      `INSERT INTO insights (
        source_id,
        title,
        category,
        tldr,
        layer2_insights,
        layer3_content,
        generation_status,
        generation_cost_usd,
        generation_duration_seconds
      ) VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9)
      RETURNING *`,
      [
        sourceId,
        insightResult.title,
        insightResult.category || null,
        insightResult.tldr,
        JSON.stringify(insightResult.core_insights), // Fixed: was layer2_insights
        JSON.stringify(insightResult.deep_dive), // Fixed: was layer3_content
        'completed',
        claudeCost,
        generationDuration,
      ]
    );

    const savedInsight = insightQuery.rows[0];

    console.log(`✅ End-to-end processing complete!`);
    console.log(`📊 Stats:`);
    console.log(`   - Transcript cost: $${transcriptCost.toFixed(4)}`);
    console.log(`   - Claude cost: $${claudeCost.toFixed(4)}`);
    console.log(`   - Total cost: $${(transcriptCost + claudeCost).toFixed(4)}`);
    console.log(`   - Processing time: ${generationDuration}s`);

    res.json({
      success: true,
      cached: false,
      sourceId,
      insightId: savedInsight.id,
      transcript: {
        length: transcriptText.length,
        source: transcriptSource,
        language: transcriptLanguage,
        cost: transcriptCost,
      },
      insight: {
        id: savedInsight.id,
        title: savedInsight.title,
        category: savedInsight.category,
        tldr: savedInsight.tldr,
        layer2Insights: normalizeLayer2Insights(savedInsight.layer2_insights),
        layer3Content: savedInsight.layer3_content,
        generationCost: claudeCost,
        processingTime: generationDuration,
      },
      source: {
        title: videoTitle,
        channel_name: channelName,
        thumbnail_url: thumbnailUrl,
      },
      message: 'Insight generated and stored successfully',
    });
  } catch (error) {
    console.error(`❌ End-to-end processing failed:`, error);
    next(error);
  }
});

// Database statistics endpoint
app.get('/api/sources/stats', async (req: Request, res: Response, next: NextFunction) => {
  try {
    const stats = await getSourceStats();
    res.json({
      success: true,
      stats,
    });
  } catch (error) {
    next(error);
  }
});

// ==========================================
// AUTHENTICATION ENDPOINTS
// ==========================================

// Apple Sign-In
app.post('/api/auth/apple', async (req: Request, res: Response, next: NextFunction) => {
  try {
    const { identityToken, user } = req.body;

    if (!identityToken) {
      return res.status(400).json({
        error: 'Missing identityToken',
        message: 'Please provide Apple Sign-In identity token',
      });
    }

    console.log(`🍎 Apple Sign-In request received`);

    // Verify Apple identity token
    const appleUser = await verifyAppleToken(identityToken);
    const appleId = appleUser.sub;  // Apple's unique user ID

    console.log(`✅ Apple token verified for user: ${appleId}`);

    // Check if user already exists
    let existingUser = await query(
      'SELECT * FROM users WHERE apple_id = $1',
      [appleId]
    );

    let userId: string;
    let isNewUser = false;

    if (existingUser.rows.length === 0) {
      // Create new user
      const email = appleUser.email || user?.email || null;
      const result = await query(
        `INSERT INTO users (user_type, apple_id, email, subscription_tier)
         VALUES ('registered', $1, $2, 'free')
         RETURNING id, apple_id, email, subscription_tier`,
        [appleId, email]
      );

      userId = result.rows[0].id;
      isNewUser = true;
      console.log(`✅ Created new user via Apple Sign-In: ${userId}`);
    } else {
      userId = existingUser.rows[0].id;
      console.log(`✅ Existing Apple user logged in: ${userId}`);
    }

    // Generate JWT token
    const token = generateToken(userId, 'registered');

    res.json({
      success: true,
      user: {
        id: userId,
        userType: 'registered',
        email: appleUser.email || user?.email,
        subscriptionTier: isNewUser ? 'free' : existingUser.rows[0].subscription_tier,
      },
      token,
      isNewUser,
      message: isNewUser ? 'Account created successfully' : 'Login successful',
    });
  } catch (error) {
    console.error('❌ Apple Sign-In failed:', error);
    next(error);
  }
});

// Google OAuth
app.post('/api/auth/google', async (req: Request, res: Response, next: NextFunction) => {
  try {
    const { idToken } = req.body;

    if (!idToken) {
      return res.status(400).json({
        error: 'Missing idToken',
        message: 'Please provide Google OAuth ID token',
      });
    }

    console.log(`🔵 Google OAuth request received`);

    // Verify Google ID token
    const googleUser = await verifyGoogleToken(idToken);
    const googleId = googleUser.sub;  // Google's unique user ID

    console.log(`✅ Google token verified for user: ${googleId}`);
    console.log(`   Email: ${googleUser.email}`);

    // Check if user already exists
    let existingUser = await query(
      'SELECT * FROM users WHERE google_id = $1',
      [googleId]
    );

    let userId: string;
    let isNewUser = false;

    if (existingUser.rows.length === 0) {
      // Create new user
      const result = await query(
        `INSERT INTO users (user_type, google_id, email, subscription_tier)
         VALUES ('registered', $1, $2, 'free')
         RETURNING id, google_id, email, subscription_tier`,
        [googleId, googleUser.email]
      );

      userId = result.rows[0].id;
      isNewUser = true;
      console.log(`✅ Created new user via Google OAuth: ${userId}`);
    } else {
      userId = existingUser.rows[0].id;
      console.log(`✅ Existing Google user logged in: ${userId}`);
    }

    // Generate JWT token
    const token = generateToken(userId, 'registered');

    res.json({
      success: true,
      user: {
        id: userId,
        userType: 'registered',
        email: googleUser.email,
        name: googleUser.name,
        picture: googleUser.picture,
        subscriptionTier: isNewUser ? 'free' : existingUser.rows[0].subscription_tier,
      },
      token,
      isNewUser,
      message: isNewUser ? 'Account created successfully' : 'Login successful',
    });
  } catch (error) {
    console.error('❌ Google OAuth failed:', error);
    next(error);
  }
});

// ==========================================
// USER MANAGEMENT ENDPOINTS
// ==========================================

// Create anonymous user (device-based)
app.post('/api/auth/anonymous', async (req: Request, res: Response, next: NextFunction) => {
  try {
    const { device_id } = req.body;

    if (!device_id || typeof device_id !== 'string') {
      return res.status(400).json({
        error: 'Missing device_id',
        message: 'Please provide a device_id (iOS device UUID)',
      });
    }

    console.log(`📱 Anonymous user request for device: ${device_id.substring(0, 8)}...`);

    // Check if device already has an anonymous user
    const existing = await query(
      'SELECT * FROM users WHERE device_id = $1 AND user_type = $2',
      [device_id, 'anonymous']
    );

    if (existing.rows.length > 0) {
      console.log(`✅ Found existing anonymous user: ${existing.rows[0].id}`);
      return res.json({
        success: true,
        user: {
          id: existing.rows[0].id,
          userType: 'anonymous',
          deviceId: device_id,
          subscriptionTier: existing.rows[0].subscription_tier,
        },
        cached: true,
        message: 'Existing anonymous user found',
      });
    }

    // Create new anonymous user
    const result = await query(
      `INSERT INTO users (user_type, device_id, subscription_tier)
       VALUES ('anonymous', $1, 'free')
       RETURNING id, user_type, device_id, subscription_tier`,
      [device_id]
    );

    const newUser = result.rows[0];
    console.log(`✅ Created new anonymous user: ${newUser.id}`);

    res.json({
      success: true,
      user: {
        id: newUser.id,
        userType: 'anonymous',
        deviceId: device_id,
        subscriptionTier: newUser.subscription_tier,
      },
      cached: false,
      message: 'Anonymous user created successfully',
    });
  } catch (error) {
    console.error('❌ Failed to create anonymous user:', error);
    next(error);
  }
});

// Create test user (for development/testing)
app.post('/api/users/test', async (req: Request, res: Response, next: NextFunction) => {
  try {
    const { email } = req.body;
    const user = await createTestUser(email);

    res.json({
      success: true,
      user: {
        id: user.id,
        email: user.email,
        subscriptionTier: user.subscription_tier,
      },
      message: 'Test user created successfully. Use this ID in X-User-Id header.',
    });
  } catch (error) {
    next(error);
  }
});

// Get user profile
app.get('/api/users/me', authenticateUser, async (req: Request, res: Response, next: NextFunction) => {
  try {
    const userId = req.userId!;

    // Ensure user exists
    await getOrCreateUser(userId);

    const profile = await getUserProfile(userId);

    if (!profile) {
      return res.status(404).json({
        error: 'User not found',
        message: 'User profile not found',
      });
    }

    res.json({
      success: true,
      profile,
    });
  } catch (error) {
    next(error);
  }
});

// ==========================================
// USER HISTORY ENDPOINTS
// ==========================================

// Get user's viewing history (with pagination)
app.get('/api/users/history', authenticateUser, async (req: Request, res: Response, next: NextFunction) => {
  try {
    const userId = req.userId!;
    const limit = parseInt(req.query.limit as string) || 100;
    const offset = parseInt(req.query.offset as string) || 0;
    const recent = req.query.recent === 'true'; // Last 7 days only

    let history;
    if (recent) {
      history = await getRecentHistory(userId);
    } else {
      history = await getUserHistory(userId, limit, offset);
    }

    const totalCount = await getHistoryCount(userId);

    res.json({
      success: true,
      history,
      pagination: {
        total: totalCount,
        limit,
        offset,
        hasMore: offset + history.length < totalCount,
      },
    });
  } catch (error) {
    next(error);
  }
});

// Add insight to history (or update last viewed timestamp)
app.post('/api/users/history/:insightId', authenticateUser, async (req: Request, res: Response, next: NextFunction) => {
  try {
    const userId = req.userId!;
    const { insightId } = req.params;

    // Ensure user exists
    await getOrCreateUser(userId);

    // Verify insight exists
    const insightCheck = await query('SELECT id FROM insights WHERE id = $1', [insightId]);
    if (insightCheck.rows.length === 0) {
      return res.status(404).json({
        error: 'Insight not found',
        message: `No insight found with ID: ${insightId}`,
      });
    }

    await addToHistory(userId, insightId);

    res.json({
      success: true,
      message: 'Added to history successfully',
    });
  } catch (error) {
    next(error);
  }
});

// Remove insight from history
app.delete('/api/users/history/:insightId', authenticateUser, async (req: Request, res: Response, next: NextFunction) => {
  try {
    const userId = req.userId!;
    const { insightId } = req.params;

    await removeFromHistory(userId, insightId);

    res.json({
      success: true,
      message: 'Removed from history successfully',
    });
  } catch (error) {
    next(error);
  }
});

// Clear all history
app.delete('/api/users/history', authenticateUser, async (req: Request, res: Response, next: NextFunction) => {
  try {
    const userId = req.userId!;

    await clearUserHistory(userId);

    res.json({
      success: true,
      message: 'All history cleared successfully',
    });
  } catch (error) {
    next(error);
  }
});

// ==========================================
// USER FAVORITES ENDPOINTS
// ==========================================

// Get user's favorites
app.get('/api/users/favorites', authenticateUser, async (req: Request, res: Response, next: NextFunction) => {
  try {
    const userId = req.userId!;

    const result = await query<any>(`
      SELECT
        uf.id,
        uf.created_at as favorited_at,
        i.id as insight_id,
        i.title,
        i.tldr,
        i.layer2_insights,
        i.layer3_content,
        i.created_at,
        s.id as source_id,
        s.url as source_url,
        s.source_type,
        s.title as video_title,
        s.channel_name,
        s.thumbnail_url,
        s.duration_seconds
      FROM user_favorites uf
      INNER JOIN insights i ON uf.insight_id = i.id
      INNER JOIN sources s ON i.source_id = s.id
      WHERE uf.user_id = $1
      ORDER BY uf.created_at DESC
    `, [userId]);

    res.json({
      success: true,
      favorites: result.rows,
      count: result.rows.length,
    });
  } catch (error) {
    next(error);
  }
});

// Add to favorites (with freemium limit check)
app.post('/api/users/favorites/:insightId', authenticateUser, async (req: Request, res: Response, next: NextFunction) => {
  try {
    const userId = req.userId!;
    const { insightId } = req.params;

    // Get user profile to check subscription tier
    const profile = await getUserProfile(userId);
    if (!profile) {
      return res.status(404).json({
        error: 'User not found',
      });
    }

    // Check if already favorited
    const existing = await query(
      'SELECT id FROM user_favorites WHERE user_id = $1 AND insight_id = $2',
      [userId, insightId]
    );

    if (existing.rows.length > 0) {
      return res.json({
        success: true,
        message: 'Already in favorites',
        currentCount: profile.favoritesCount,
      });
    }

    // Check freemium limit
    if (profile.favoritesCount >= profile.favoritesLimit) {
      return res.status(403).json({
        error: 'FAVORITES_LIMIT_REACHED',
        message: '已达免费收藏上限（10个）。升级至 Pro 解锁无限收藏！',
        currentCount: profile.favoritesCount,
        limit: profile.favoritesLimit,
      });
    }

    // Verify insight exists
    const insightCheck = await query('SELECT id FROM insights WHERE id = $1', [insightId]);
    if (insightCheck.rows.length === 0) {
      return res.status(404).json({
        error: 'Insight not found',
        message: `No insight found with ID: ${insightId}`,
      });
    }

    // Add to favorites
    await query(`
      INSERT INTO user_favorites (user_id, insight_id)
      VALUES ($1, $2)
    `, [userId, insightId]);

    res.json({
      success: true,
      message: 'Added to favorites successfully',
      currentCount: profile.favoritesCount + 1,
      limit: profile.favoritesLimit,
    });
  } catch (error) {
    next(error);
  }
});

// Remove from favorites
app.delete('/api/users/favorites/:insightId', authenticateUser, async (req: Request, res: Response, next: NextFunction) => {
  try {
    const userId = req.userId!;
    const { insightId } = req.params;

    await query(`
      DELETE FROM user_favorites
      WHERE user_id = $1 AND insight_id = $2
    `, [userId, insightId]);

    res.json({
      success: true,
      message: 'Removed from favorites successfully',
    });
  } catch (error) {
    next(error);
  }
});

// Check if insight is favorited
app.get('/api/users/favorites/:insightId/check', authenticateUser, async (req: Request, res: Response, next: NextFunction) => {
  try {
    const userId = req.userId!;
    const { insightId } = req.params;

    const result = await query(
      'SELECT id FROM user_favorites WHERE user_id = $1 AND insight_id = $2',
      [userId, insightId]
    );

    res.json({
      success: true,
      isFavorited: result.rows.length > 0,
    });
  } catch (error) {
    next(error);
  }
});

// ==========================================
// ADMIN / MIGRATION ENDPOINTS (Development only)
// ==========================================

// Run anonymous user migration
app.post('/api/admin/migrate/anonymous-users', async (req: Request, res: Response, next: NextFunction) => {
  try {
    console.log('🔄 Running anonymous user migration...');

    // Add user_type column
    await query(`
      ALTER TABLE users
      ADD COLUMN IF NOT EXISTS user_type VARCHAR(20) DEFAULT 'registered'
      CHECK (user_type IN ('anonymous', 'registered'));
    `);

    // Add device_id column
    await query(`
      ALTER TABLE users
      ADD COLUMN IF NOT EXISTS device_id TEXT UNIQUE;
    `);

    // Create indexes
    await query(`CREATE INDEX IF NOT EXISTS idx_users_device_id ON users(device_id);`);
    await query(`CREATE INDEX IF NOT EXISTS idx_users_user_type ON users(user_type);`);

    // Update existing users
    await query(`UPDATE users SET user_type = 'registered' WHERE user_type IS NULL;`);

    res.json({
      success: true,
      message: 'Anonymous user migration completed successfully',
      changes: [
        'Added user_type column (anonymous | registered)',
        'Added device_id column (for device fingerprinting)',
        'Created indexes for fast lookups',
        'Updated existing users to registered type'
      ]
    });
  } catch (error) {
    console.error('❌ Migration failed:', error);
    next(error);
  }
});

// TODO: Import and mount route handlers
// import authRoutes from './routes/auth';
// import insightsRoutes from './routes/insights';
// app.use('/api/auth', authRoutes);
// app.use('/api/insights', insightsRoutes);

// 404 handler
app.use((req: Request, res: Response) => {
  res.status(404).json({
    error: 'Not Found',
    message: `Route ${req.method} ${req.path} not found`,
    statusCode: 404,
  });
});

// Error handler
app.use((err: Error, req: Request, res: Response, next: NextFunction) => {
  console.error('Error:', err);

  const statusCode = (err as any).statusCode || 500;
  const message = err.message || 'Internal server error';

  res.status(statusCode).json({
    error: err.name || 'Error',
    message,
    statusCode,
    ...(config.nodeEnv === 'development' && { stack: err.stack }),
  } as ApiError);
});

// Server startup
async function startServer() {
  try {
    console.log('🚀 Starting InsightSphere API server...');
    console.log(`📦 Environment: ${config.nodeEnv}`);

    // Initialize database
    initDatabase();
    const dbConnected = await testConnection();

    if (!dbConnected) {
      console.warn('⚠️  Database connection failed, but server will start anyway');
      console.warn('⚠️  Database-dependent endpoints will not work until connection is established');
    }

    // Start listening
    const server = app.listen(config.port, () => {
      console.log(`✅ Server running on port ${config.port}`);
      console.log(`🌐 API URL: ${config.apiBaseUrl}`);
      console.log(`📊 Feature flags:`, {
        subscriptions: config.enableSubscriptions,
        autoInsights: config.enableAutoInsights,
      });
    });

    // Graceful shutdown
    const gracefulShutdown = async (signal: string) => {
      console.log(`\n⚠️  Received ${signal}. Starting graceful shutdown...`);

      server.close(async () => {
        console.log('✅ HTTP server closed');

        try {
          await closeDatabase();
          console.log('✅ Database connections closed');
          process.exit(0);
        } catch (error) {
          console.error('❌ Error during shutdown:', error);
          process.exit(1);
        }
      });

      // Force shutdown after 10 seconds
      setTimeout(() => {
        console.error('❌ Forced shutdown after timeout');
        process.exit(1);
      }, 10000);
    };

    process.on('SIGTERM', () => gracefulShutdown('SIGTERM'));
    process.on('SIGINT', () => gracefulShutdown('SIGINT'));
  } catch (error) {
    console.error('❌ Failed to start server:', error);
    process.exit(1);
  }
}

// Start the server
startServer();

export default app;
