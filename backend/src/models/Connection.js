import { query } from '../config/database.js';

export const Connection = {
  async create(userId, connectedUserId) {
    const result = await query(
      'INSERT INTO user_connections (user_id, connected_user_id, status) VALUES ($1, $2, $3) RETURNING *',
      [userId, connectedUserId, 'pending']
    );
    return result.rows[0];
  },

  async accept(connectionId) {
    const result = await query(
      'UPDATE user_connections SET status = $1 WHERE id = $2 RETURNING *',
      ['accepted', connectionId]
    );
    return result.rows[0];
  },

  async findByUserId(userId) {
    const result = await query(
      `SELECT uc.*, u.username, u.first_name, u.last_name, u.profile_picture
       FROM user_connections uc
       JOIN users u ON u.id = uc.connected_user_id
       WHERE uc.user_id = $1 AND uc.status = 'accepted'`,
      [userId]
    );
    return result.rows;
  },

  async findPending(userId) {
    const result = await query(
      `SELECT uc.*, u.username, u.first_name, u.last_name, u.profile_picture
       FROM user_connections uc
       JOIN users u ON u.id = uc.user_id
       WHERE uc.connected_user_id = $1 AND uc.status = 'pending'`,
      [userId]
    );
    return result.rows;
  },

  async delete(connectionId) {
    await query('DELETE FROM user_connections WHERE id = $1', [connectionId]);
  }
};
