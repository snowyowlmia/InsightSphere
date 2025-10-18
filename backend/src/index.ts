import express, { Application, Request, Response, NextFunction } from 'express';
import cors from 'cors';
import helmet from 'helmet';
import rateLimit from 'express-rate-limit';
import { config } from './utils/config';
import { initDatabase, testConnection, closeDatabase, query } from './utils/database';
import { ApiError } from './types';
import { getTranscript, checkTranscriptService } from './services/transcriptService';
import { storeSource, findSourceByUrl, getSourceStats } from './services/sourceService';
import { generateInsightFromTranscript, calculateClaudeCost } from './services/claudeService';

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

    console.log(`\n🚀 Processing video URL: ${url}`);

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
