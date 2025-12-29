import { query } from '../config/database.js';

export const User = {
  async create(userData) {
    const { strava_id, username, first_name, last_name, profile_picture, access_token, refresh_token, token_expires_at } = userData;
    const result = await query(
      `INSERT INTO users (strava_id, username, first_name, last_name, profile_picture, access_token, refresh_token, token_expires_at)
       VALUES ($1, $2, $3, $4, $5, $6, $7, $8)
       ON CONFLICT (strava_id) DO UPDATE SET
         username = EXCLUDED.username,
         first_name = EXCLUDED.first_name,
         last_name = EXCLUDED.last_name,
         profile_picture = EXCLUDED.profile_picture,
         access_token = EXCLUDED.access_token,
         refresh_token = EXCLUDED.refresh_token,
         token_expires_at = EXCLUDED.token_expires_at,
         updated_at = NOW()
       RETURNING *`,
      [strava_id, username, first_name, last_name, profile_picture, access_token, refresh_token, token_expires_at]
    );
    return result.rows[0];
  },

  async findById(id) {
    const result = await query('SELECT * FROM users WHERE id = $1', [id]);
    return result.rows[0];
  },

  async findByStravaId(stravaId) {
    const result = await query('SELECT * FROM users WHERE strava_id = $1', [stravaId]);
    return result.rows[0];
  },

  async search(searchTerm) {
    const result = await query(
      `SELECT id, strava_id, username, first_name, last_name, profile_picture 
       FROM users 
       WHERE username ILIKE $1 OR first_name ILIKE $1 OR last_name ILIKE $1
       LIMIT 20`,
      [`%${searchTerm}%`]
    );
    return result.rows;
  },

  async updateTokens(userId, accessToken, refreshToken, expiresAt) {
    const result = await query(
      'UPDATE users SET access_token = $1, refresh_token = $2, token_expires_at = $3, updated_at = NOW() WHERE id = $4 RETURNING *',
      [accessToken, refreshToken, expiresAt, userId]
    );
    return result.rows[0];
  }
};
