import dotenv from 'dotenv';

dotenv.config();

interface Config {
  // Server
  nodeEnv: string;
  port: number;
  apiBaseUrl: string;

  // Database
  databaseUrl: string;
  supabaseUrl: string;
  supabaseAnonKey: string;
  supabaseServiceKey: string;

  // Redis
  redisUrl: string;

  // AI APIs
  anthropicApiKey: string;
  openaiApiKey: string;

  // YouTube
  youtubeApiKey: string;

  // Authentication
  jwtSecret: string;
  jwtExpiresIn: string;

  // OAuth
  googleClientId: string;
  googleClientSecret: string;
  appleClientId: string;
  appleTeamId: string;
  appleKeyId: string;
  applePrivateKeyPath: string;
  wechatAppId: string;
  wechatAppSecret: string;

  // Rate Limiting
  rateLimitWindowMs: number;
  rateLimitMaxRequests: number;

  // Feature Flags
  enableSubscriptions: boolean;
  enableAutoInsights: boolean;

  // Business Logic
  freeTierFavoritesLimit: number;
  premiumMonthlyPrice: number;
}

function getEnvVar(key: string, defaultValue?: string): string {
  const value = process.env[key] || defaultValue;
  if (!value) {
    throw new Error(`Missing required environment variable: ${key}`);
  }
  return value;
}

function getJwtSecret(): string {
  const value = getEnvVar('JWT_SECRET');
  if (value.trim().length < 32 ||
      value === 'insightsphere-secret-key-change-in-production' ||
      value.startsWith('your-') || value.startsWith('<')) {
    throw new Error('JWT_SECRET must be a randomly generated secret of at least 32 characters');
  }
  return value;
}

function getEnvVarOptional(key: string, defaultValue: string = ''): string {
  return process.env[key] || defaultValue;
}

function getEnvVarNumber(key: string, defaultValue: number): number {
  const value = process.env[key];
  return value ? parseInt(value, 10) : defaultValue;
}

function getEnvVarBoolean(key: string, defaultValue: boolean): boolean {
  const value = process.env[key];
  if (!value) return defaultValue;
  return value.toLowerCase() === 'true';
}

export const config: Config = {
  // Server
  nodeEnv: getEnvVar('NODE_ENV', 'development'),
  port: getEnvVarNumber('PORT', 3000),
  apiBaseUrl: getEnvVar('API_BASE_URL', 'http://localhost:3000'),

  // Database
  databaseUrl: getEnvVar('DATABASE_URL'),
  supabaseUrl: getEnvVar('SUPABASE_URL'),
  supabaseAnonKey: getEnvVar('SUPABASE_ANON_KEY'),
  supabaseServiceKey: getEnvVar('SUPABASE_SERVICE_KEY'),

  // Redis
  redisUrl: getEnvVar('REDIS_URL', 'redis://localhost:6379'),

  // AI APIs
  anthropicApiKey: getEnvVar('ANTHROPIC_API_KEY'),
  openaiApiKey: getEnvVar('OPENAI_API_KEY'),

  // YouTube
  youtubeApiKey: getEnvVar('YOUTUBE_API_KEY'),

  // Authentication
  jwtSecret: getJwtSecret(),
  jwtExpiresIn: getEnvVar('JWT_EXPIRES_IN', '7d'),

  // OAuth (optional in development)
  googleClientId: getEnvVarOptional('GOOGLE_CLIENT_ID'),
  googleClientSecret: getEnvVarOptional('GOOGLE_CLIENT_SECRET'),
  appleClientId: getEnvVarOptional('APPLE_CLIENT_ID'),
  appleTeamId: getEnvVarOptional('APPLE_TEAM_ID'),
  appleKeyId: getEnvVarOptional('APPLE_KEY_ID'),
  applePrivateKeyPath: getEnvVarOptional('APPLE_PRIVATE_KEY_PATH'),
  wechatAppId: getEnvVarOptional('WECHAT_APP_ID'),
  wechatAppSecret: getEnvVarOptional('WECHAT_APP_SECRET'),

  // Rate Limiting
  rateLimitWindowMs: getEnvVarNumber('RATE_LIMIT_WINDOW_MS', 900000), // 15 min
  rateLimitMaxRequests: getEnvVarNumber('RATE_LIMIT_MAX_REQUESTS', 100),

  // Feature Flags
  enableSubscriptions: getEnvVarBoolean('ENABLE_SUBSCRIPTIONS', false),
  enableAutoInsights: getEnvVarBoolean('ENABLE_AUTO_INSIGHTS', false),

  // Business Logic
  freeTierFavoritesLimit: getEnvVarNumber('FREE_TIER_FAVORITES_LIMIT', 10),
  premiumMonthlyPrice: parseFloat(getEnvVar('PREMIUM_MONTHLY_PRICE', '4.99')),
};

export default config;
