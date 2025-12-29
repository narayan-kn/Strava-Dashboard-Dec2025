#!/bin/bash

echo "🚀 Building Strava Dashboard Application..."

# Backend Models
echo "📦 Creating backend models..."

cat > backend/src/models/User.js << 'EOF'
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
EOF

cat > backend/src/models/Activity.js << 'EOF'
import { query } from '../config/database.js';

export const Activity = {
  async create(activityData) {
    const {
      user_id, strava_activity_id, name, type, distance, moving_time, elapsed_time,
      total_elevation_gain, start_date, start_latlng, end_latlng, summary_polyline,
      average_speed, max_speed, average_heartrate, max_heartrate, kudos_count
    } = activityData;

    const result = await query(
      `INSERT INTO activities (
        user_id, strava_activity_id, name, type, distance, moving_time, elapsed_time,
        total_elevation_gain, start_date, start_latlng_lat, start_latlng_lng,
        end_latlng_lat, end_latlng_lng, summary_polyline, average_speed, max_speed,
        average_heartrate, max_heartrate, kudos_count
      ) VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9, $10, $11, $12, $13, $14, $15, $16, $17, $18, $19)
      ON CONFLICT (strava_activity_id) DO UPDATE SET
        name = EXCLUDED.name,
        distance = EXCLUDED.distance,
        moving_time = EXCLUDED.moving_time,
        kudos_count = EXCLUDED.kudos_count,
        updated_at = NOW()
      RETURNING *`,
      [
        user_id, strava_activity_id, name, type, distance, moving_time, elapsed_time,
        total_elevation_gain, start_date, start_latlng?.[0], start_latlng?.[1],
        end_latlng?.[0], end_latlng?.[1], summary_polyline, average_speed, max_speed,
        average_heartrate, max_heartrate, kudos_count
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
EOF

cat > backend/src/models/Connection.js << 'EOF'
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
EOF

echo "✅ Backend models created"

# Backend Services
echo "📦 Creating backend services..."

cat > backend/src/services/strava.service.js << 'EOF'
import axios from 'axios';
import { stravaConfig } from '../config/strava.js';

export const stravaService = {
  async exchangeToken(code) {
    try {
      const response = await axios.post(stravaConfig.tokenUrl, {
        client_id: stravaConfig.clientId,
        client_secret: stravaConfig.clientSecret,
        code,
        grant_type: 'authorization_code',
      });
      return response.data;
    } catch (error) {
      throw new Error('Failed to exchange authorization code');
    }
  },

  async refreshToken(refreshToken) {
    try {
      const response = await axios.post(stravaConfig.tokenUrl, {
        client_id: stravaConfig.clientId,
        client_secret: stravaConfig.clientSecret,
        refresh_token: refreshToken,
        grant_type: 'refresh_token',
      });
      return response.data;
    } catch (error) {
      throw new Error('Failed to refresh token');
    }
  },

  async getAthlete(accessToken) {
    try {
      const response = await axios.get(`${stravaConfig.apiBaseUrl}/athlete`, {
        headers: { Authorization: `Bearer ${accessToken}` },
      });
      return response.data;
    } catch (error) {
      throw new Error('Failed to fetch athlete data');
    }
  },

  async getActivities(accessToken, page = 1, perPage = 30) {
    try {
      const response = await axios.get(`${stravaConfig.apiBaseUrl}/athlete/activities`, {
        headers: { Authorization: `Bearer ${accessToken}` },
        params: { page, per_page: perPage },
      });
      return response.data;
    } catch (error) {
      throw new Error('Failed to fetch activities');
    }
  },

  async getActivity(accessToken, activityId) {
    try {
      const response = await axios.get(`${stravaConfig.apiBaseUrl}/activities/${activityId}`, {
        headers: { Authorization: `Bearer ${accessToken}` },
      });
      return response.data;
    } catch (error) {
      throw new Error('Failed to fetch activity details');
    }
  },

  async getAthleteStats(accessToken, athleteId) {
    try {
      const response = await axios.get(`${stravaConfig.apiBaseUrl}/athletes/${athleteId}/stats`, {
        headers: { Authorization: `Bearer ${accessToken}` },
      });
      return response.data;
    } catch (error) {
      throw new Error('Failed to fetch athlete stats');
    }
  }
};
EOF

cat > backend/src/services/user.service.js << 'EOF'
import { User } from '../models/User.js';
import { Activity } from '../models/Activity.js';

export const userService = {
  async createOrUpdateUser(stravaData, tokens) {
    const userData = {
      strava_id: stravaData.id,
      username: stravaData.username,
      first_name: stravaData.firstname,
      last_name: stravaData.lastname,
      profile_picture: stravaData.profile,
      access_token: tokens.access_token,
      refresh_token: tokens.refresh_token,
      token_expires_at: new Date(tokens.expires_at * 1000),
    };
    return await User.create(userData);
  },

  async getUserProfile(userId) {
    const user = await User.findById(userId);
    if (!user) throw new Error('User not found');
    
    delete user.access_token;
    delete user.refresh_token;
    return user;
  },

  async searchUsers(searchTerm) {
    return await User.search(searchTerm);
  },

  async getUserActivities(userId, limit, offset) {
    return await Activity.findByUserId(userId, limit, offset);
  },

  async getUserStats(userId, startDate, endDate) {
    return await Activity.getStats(userId, startDate, endDate);
  }
};
EOF

cat > backend/src/services/compare.service.js << 'EOF'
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
EOF

echo "✅ Backend services created"

# Continue with more files...
echo "📦 Creating middleware..."

cat > backend/src/middleware/auth.middleware.js << 'EOF'
import jwt from 'jsonwebtoken';
import { User } from '../models/User.js';

export const authenticate = async (req, res, next) => {
  try {
    const token = req.headers.authorization?.split(' ')[1] || req.session?.token;
    
    if (!token) {
      return res.status(401).json({ error: { message: 'Authentication required' } });
    }
    
    const decoded = jwt.verify(token, process.env.JWT_SECRET || 'your-jwt-secret');
    const user = await User.findById(decoded.userId);
    
    if (!user) {
      return res.status(401).json({ error: { message: 'User not found' } });
    }
    
    req.user = user;
    next();
  } catch (error) {
    return res.status(401).json({ error: { message: 'Invalid or expired token' } });
  }
};

export const optionalAuth = async (req, res, next) => {
  try {
    const token = req.headers.authorization?.split(' ')[1] || req.session?.token;
    
    if (token) {
      const decoded = jwt.verify(token, process.env.JWT_SECRET || 'your-jwt-secret');
      const user = await User.findById(decoded.userId);
      if (user) req.user = user;
    }
  } catch (error) {
    // Continue without authentication
  }
  next();
};
EOF

cat > backend/src/middleware/validation.middleware.js << 'EOF'
import { validationResult } from 'express-validator';

export const validate = (req, res, next) => {
  const errors = validationResult(req);
  if (!errors.isEmpty()) {
    return res.status(400).json({ errors: errors.array() });
  }
  next();
};
EOF

echo "✅ Middleware created"

echo "🎉 Backend structure created successfully!"
echo "Next: Creating controllers and routes..."

