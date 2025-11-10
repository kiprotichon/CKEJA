import pool from '../../SRC/db/connection.js';
import path from 'path';
import { fileURLToPath } from 'url';

const __dirname = path.dirname(fileURLToPath(import.meta.url));

export const create = async (req, res) => {
  const {
    title, description, price, address, city,
    bedrooms, bathrooms, area
  } = req.body;
  const userId = req.user.id;
  const image = req.file ? `/uploads/${req.file.filename}` : null;

  try {
    const [result] = await pool.execute(
      `INSERT INTO properties
       (title, description, price, address, city, bedrooms, bathrooms, area, image, user_id)
       VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)`,
      [title, description, price, address, city, bedrooms, bathrooms, area, image, userId]
    );
    res.json({ id: result.insertId });
  } catch (err) {
    console.error(err);
    res.status(500).json({ error: 'Database error' });
  }
};

export const list = async (req, res) => {
  let { city, minPrice, maxPrice, bedrooms } = req.query;
  let sql = 'SELECT * FROM properties WHERE 1=1';
  const params = [];

  if (city) { sql += ' AND city LIKE ?'; params.push(`%${city}%`); }
  if (minPrice) { sql += ' AND price >= ?'; params.push(minPrice); }
  if (maxPrice) { sql += ' AND price <= ?'; params.push(maxPrice); }
  if (bedrooms) { sql += ' AND bedrooms = ?'; params.push(bedrooms); }

  try {
    const [rows] = await pool.execute(sql, params);
    res.json(rows);
  } catch (err) {
    res.status(500).json({ error: 'Database error' });
  }
};

export const get = async (req, res) => {
  const { id } = req.params;
  const [rows] = await pool.execute('SELECT * FROM properties WHERE id = ?', [id]);
  if (!rows[0]) return res.status(404).json({ error: 'Not found' });
  res.json(rows[0]);
};

export const remove = async (req, res) => {
  const { id } = req.params;
  const userId = req.user.id;

  const [rows] = await pool.execute('SELECT * FROM properties WHERE id = ?', [id]);
  const prop = rows[0];
  if (!prop) return res.status(404).json({ error: 'Not found' });
  if (prop.user_id !== userId) return res.status(403).json({ error: 'Forbidden' });

  await pool.execute('DELETE FROM properties WHERE id = ?', [id]);

  // Delete image file
  if (prop.image) {
    const filePath = path.join(__dirname, '../../uploads', path.basename(prop.image));
    import('fs').then(fs => fs.unlink(filePath, () => {}));
  }

  res.status(204).send();
};