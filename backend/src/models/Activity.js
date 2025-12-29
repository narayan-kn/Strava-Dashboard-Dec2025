import { query } from '../config/database.js';

export const Activity = {
  async create(activityData) {
    const {
      user_id, strava_activity_id, name, type, distance, moving_time, elapsed_time,
      total_elevation_gain, start_date, start_latlng, end_latlng, summary_polyline,
      average_speed, max_speed, average_heartrate, max_heartrate, kudos_count,
      location_city, location_state, location_country
    } = activityData;

    const result = await query(
      `INSERT INTO activities (
        user_id, strava_activity_id, name, type, distance, moving_time, elapsed_time,
        total_elevation_gain, start_date, start_latlng_lat, start_latlng_lng,
        end_latlng_lat, end_latlng_lng, summary_polyline, average_speed, max_speed,
        average_heartrate, max_heartrate, kudos_count, location_city, location_state, location_country
      ) VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9, $10, $11, $12, $13, $14, $15, $16, $17, $18, $19, $20, $21, $22)
      ON CONFLICT (strava_activity_id) DO UPDATE SET
        name = EXCLUDED.name,
        distance = EXCLUDED.distance,
        moving_time = EXCLUDED.moving_time,
        kudos_count = EXCLUDED.kudos_count,
        location_city = EXCLUDED.location_city,
        location_state = EXCLUDED.location_state,
        location_country = EXCLUDED.location_country,
        updated_at = NOW()
      RETURNING *`,
      [
        user_id, strava_activity_id, name, type, distance, moving_time, elapsed_time,
        total_elevation_gain, start_date, start_latlng?.[0], start_latlng?.[1],
        end_latlng?.[0], end_latlng?.[1], summary_polyline, average_speed, max_speed,
        average_heartrate, max_heartrate, kudos_count, location_city, location_state, location_country
      ]
    );
    return result.rows[0];
  },

  async findByUserId(userId, limit = 20, offset = 0) {
    const result = await query(
      'SELECT * FROM activities WHERE user_id = $1 ORDER BY start_date DESC LIMIT $2 OFFSET $3',
      [userId, limit, offset]
    );
    return result.rows;
  },

  async findById(id) {
    const result = await query('SELECT * FROM activities WHERE id = $1', [id]);
    return result.rows[0];
  },

  async findByStravaId(stravaActivityId) {
    const result = await query('SELECT * FROM activities WHERE strava_activity_id = $1', [stravaActivityId]);
    return result.rows[0];
  },

  async getUniqueCities(userId) {
    const result = await query(
      `SELECT
        location_city,
        location_state,
        location_country,
        COUNT(*) as activity_count,
        SUM(distance) as total_distance,
        MIN(start_date) as first_run,
        MAX(start_date) as last_run
      FROM activities
      WHERE user_id = $1
        AND location_city IS NOT NULL
        AND location_city != ''
      GROUP BY location_city, location_state, location_country
      ORDER BY activity_count DESC`,
      [userId]
    );
    return result.rows;
  },

  async getStats(userId, startDate, endDate) {
    const result = await query(
      `SELECT 
        COUNT(*) as activity_count,
        SUM(distance) as total_distance,
        SUM(moving_time) as total_time,
        SUM(total_elevation_gain) as total_elevation,
        AVG(average_speed) as avg_speed,
        type
       FROM activities 
       WHERE user_id = $1 AND start_date BETWEEN $2 AND $3
       GROUP BY type`,
      [userId, startDate, endDate]
    );
    return result.rows;
  }
};
