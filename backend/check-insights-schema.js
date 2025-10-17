const { Pool } = require('pg');
require('dotenv').config();

async function checkSchema() {
  const pool = new Pool({ connectionString: process.env.DATABASE_URL });
  
  try {
    const result = await pool.query(`
      SELECT column_name, data_type 
      FROM information_schema.columns 
      WHERE table_name = 'insights'
      ORDER BY ordinal_position;
    `);
    
    console.log('Insights table columns:');
    result.rows.forEach(row => {
      console.log(`  - ${row.column_name}: ${row.data_type}`);
    });
    
    if (!result.rows.find(r => r.column_name === 'category')) {
      console.log('\n❌ ERROR: category column is MISSING!');
      console.log('Need to drop and recreate insights table');
    } else {
      console.log('\n✅ category column exists!');
    }
  } catch (error) {
    console.error('Error:', error.message);
  } finally {
    await pool.end();
  }
}

checkSchema();
