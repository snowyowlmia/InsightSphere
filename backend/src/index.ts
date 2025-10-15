import express, { Application, Request, Response, NextFunction } from 'express';
import cors from 'cors';
import helmet from 'helmet';
import rateLimit from 'express-rate-limit';
import { config } from './utils/config';
import { initDatabase, testConnection, closeDatabase } from './utils/database';
import { ApiError } from './types';
import { getTranscript, checkTranscriptService } from './services/transcriptService';
import { storeSource, findSourceByUrl, getSourceStats } from './services/sourceService';

const app: Application = express();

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

// End-to-end: Process video URL → Transcript → Database
app.post('/api/insights/generate', async (req: Request, res: Response, next: NextFunction) => {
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

    if (existingSource) {
      console.log(`✅ Source already exists (cached)`);
      return res.json({
        success: true,
        cached: true,
        sourceId: existingSource.id,
        transcript: {
          length: existingSource.transcript_text.length,
          source: existingSource.transcript_source,
          cost: existingSource.whisper_cost_usd,
        },
        message: 'Transcript already exists in database',
      });
    }

    // Step 2: Fetch transcript from service
    console.log(`⏳ Fetching transcript from service...`);
    const transcriptResult = await getTranscript(url, {
      enableWhisper: true,
      useCache: true,
    });

    // Step 3: Store in database
    console.log(`💾 Storing transcript in database...`);
    const sourceId = await storeSource({
      url,
      transcriptText: transcriptResult.text,
      transcriptSource: transcriptResult.source,
      cost: transcriptResult.cost,
    });

    console.log(`✅ End-to-end processing complete!`);

    res.json({
      success: true,
      cached: false,
      sourceId,
      transcript: {
        length: transcriptResult.text.length,
        source: transcriptResult.source,
        language: transcriptResult.language,
        cost: transcriptResult.cost,
      },
      message: 'Transcript processed and stored successfully',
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
