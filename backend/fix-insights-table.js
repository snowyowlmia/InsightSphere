const { Pool } = require('pg');
const fs = require('fs');
require('dotenv').config();

async function fixTable() {
  const pool = new Pool({ connectionString: process.env.DATABASE_URL });
  
  try {
    console.log('Dropping old insights table...');
    await pool.query('DROP TABLE IF EXISTS insights CASCADE');
    console.log('✅ Old table dropped');
    
    console.log('\nCreating new insights table with all columns...');
    const sql = fs.readFileSync('./migrations/003_create_insights_table.sql', 'utf8');
    await pool.query(sql);
    console.log('✅ New table created successfully!');
    
    // Verify
    const result = await pool.query(`
      SELECT column_name FROM information_schema.columns 
      WHERE table_name = 'insights' ORDER BY ordinal_position
    `);
    console.log('\n✅ Verified columns:');
    result.rows.forEach(r => console.log(`   - ${r.column_name}`));
    
  } catch (error) {
    console.error('❌ Error:', error.message);
  } finally {
    await pool.end();
  }
}

fixTable();
