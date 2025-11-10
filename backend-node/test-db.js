// backend-node/test-db.js
import 'dotenv/config'; // ← ADD THIS LINE
import pool from './SRC/db/connection.js';

(async () => {
  try {
    const [rows] = await pool.execute('SELECT 1 + 1 AS result');
    console.log('Database Connected Successfully!');
    console.log('Result:', rows[0].result);
    process.exit(0);
  } catch (err) {
    console.error('Database Connection Failed:');
    console.error('Error:', err.message);
    if (err.code) console.error('Code:', err.code);
    process.exit(1);
  }
})();