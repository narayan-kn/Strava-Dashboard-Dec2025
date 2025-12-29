import { Activity } from '../models/Activity.js';
import { query } from '../config/database.js';

export const compareService = {
  async compareUsers(userIds, startDate, endDate) {
    const comparisons = [];
    
    for (const userId of userIds) {
      const stats = await Activity.getStats(userId, startDate, endDate);
      const user = await query('SELECT id, username, first_name, last_name FROM users WHERE id = $1', [userId]);
      
      comparisons.push({
        user: user.rows[0],
        stats: stats,
      });
    }
    
    return comparisons;
  },

  async getLeaderboard(startDate, endDate, metric = 'distance', activityType = null) {
    let queryText = `
      SELECT 
        u.id, u.username, u.first_name, u.last_name, u.profile_picture,
        COUNT(a.id) as activity_count,
        SUM(a.distance) as total_distance,
        SUM(a.moving_time) as total_time,
        SUM(a.total_elevation_gain) as total_elevation,
        AVG(a.average_speed) as avg_speed
      FROM users u
      JOIN activities a ON a.user_id = u.id
      WHERE a.start_date BETWEEN $1 AND $2
    `;
    
    const params = [startDate, endDate];
    
    if (activityType) {
      queryText += ' AND a.type = $3';
      params.push(activityType);
    }
    
    queryText += ' GROUP BY u.id ORDER BY ';
    
    switch (metric) {
      case 'distance':
        queryText += 'total_distance DESC';
        break;
      case 'elevation':
        queryText += 'total_elevation DESC';
        break;
      case 'activities':
        queryText += 'activity_count DESC';
        break;
      case 'speed':
        queryText += 'avg_speed DESC';
        break;
      default:
        queryText += 'total_distance DESC';
    }
    
    queryText += ' LIMIT 50';
    
    const result = await query(queryText, params);
    return result.rows;
  }
};
