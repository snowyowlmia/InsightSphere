// Quick script to run anonymous user migration using existing DB pool
require('dotenv').config();
const { Pool } = require('pg');

const pool = new Pool({
  connectionString: process.env.DATABASE_URL,
});

async function runMigration() {
  try {
    console.log('🔄 Running anonymous user migration...');

    // Add user_type column
    await pool.query(`
      ALTER TABLE users
      ADD COLUMN IF NOT EXISTS user_type VARCHAR(20) DEFAULT 'registered'
      CHECK (user_type IN ('anonymous', 'registered'));
    `);
    console.log('✅ Added user_type column');

    // Add device_id column
    await pool.query(`
      ALTER TABLE users
      ADD COLUMN IF NOT EXISTS device_id TEXT UNIQUE;
    `);
    console.log('✅ Added device_id column');

    // Create indexes
    await pool.query(`CREATE INDEX IF NOT EXISTS idx_users_device_id ON users(device_id);`);
    await pool.query(`CREATE INDEX IF NOT EXISTS idx_users_user_type ON users(user_type);`);
    console.log('✅ Created indexes');

    // Update existing users
    await pool.query(`UPDATE users SET user_type = 'registered' WHERE user_type IS NULL;`);
    console.log('✅ Updated existing users');

    console.log('\n🎉 Migration completed successfully!');
    process.exit(0);
  } catch (error) {
    console.error('❌ Migration failed:', error.message);
    process.exit(1);
  }
}

runMigration();
