-- Add support for anonymous users (device-based identification)
-- This enables users to use the app without signing up, with smooth migration to registered accounts

-- Add user_type column to distinguish anonymous vs registered users
ALTER TABLE users
ADD COLUMN IF NOT EXISTS user_type VARCHAR(20) DEFAULT 'registered' CHECK (user_type IN ('anonymous', 'registered'));

-- Add device_id column for anonymous user identification (iOS device UUID)
ALTER TABLE users
ADD COLUMN IF NOT EXISTS device_id TEXT UNIQUE;

-- Create indexes for faster lookups
CREATE INDEX IF NOT EXISTS idx_users_device_id ON users(device_id);
CREATE INDEX IF NOT EXISTS idx_users_user_type ON users(user_type);

-- Add comments
COMMENT ON COLUMN users.user_type IS 'User account type: anonymous (device-based) or registered (OAuth)';
COMMENT ON COLUMN users.device_id IS 'iOS device UUID for anonymous users (for data migration on sign-up)';

-- Update existing users to be 'registered' type (backwards compatible)
UPDATE users SET user_type = 'registered' WHERE user_type IS NULL;
