#!/bin/bash

echo "📦 Creating controllers..."

# Auth Controller
cat > backend/src/controllers/auth.controller.js << 'EOF'
import jwt from 'jsonwebtoken';
import { stravaService } from '../services/strava.service.js';
import { userService } from '../services/user.service.js';
import { stravaConfig } from '../config/strava.js';

export const authController = {
  getAuthUrl(req, res) {
    const scope = stravaConfig.scopes.join(',');
    const authUrl = `${stravaConfig.authorizationUrl}?client_id=${stravaConfig.clientId}&redirect_uri=${stravaConfig.redirectUri}&response_type=code&scope=${scope}`;
    res.json({ authUrl });
  },

  async handleCallback(req, res) {
    try {
      const { code } = req.query;
      
      if (!code) {
        return res.status(400).json({ error: { message: 'Authorization code required' } });
      }

      const tokenData = await stravaService.exchangeToken(code);
      const user = await userService.createOrUpdateUser(tokenData.athlete, tokenData);

      const jwtToken = jwt.sign(
        { userId: user.id, stravaId: user.strava_id },
        process.env.JWT_SECRET || 'your-jwt-secret',
        { expiresIn: '7d' }
      );

      req.session.token = jwtToken;
      req.session.userId = user.id;

      res.redirect(`${process.env.FRONTEND_URL}/dashboard?token=${jwtToken}`);
    } catch (error) {
      console.error('Auth callback error:', error);
      res.redirect(`${process.env.FRONTEND_URL}/login?error=auth_failed`);
    }
  },

  async getStatus(req, res) {
    try {
      if (!req.user) {
        return res.json({ authenticated: false });
      }

      const userProfile = await userService.getUserProfile(req.user.id);
      res.json({ authenticated: true, user: userProfile });
    } catch (error) {
      res.status(500).json({ error: { message: error.message } });
    }
  },

  logout(req, res) {
    req.session.destroy();
    res.json({ message: 'Logged out successfully' });
  },

  async getMe(req, res) {
    try {
      const userProfile = await userService.getUserProfile(req.user.id);
      res.json(userProfile);
    } catch (error) {
      res.status(500).json({ error: { message: error.message } });
    }
  }
};
EOF

# Strava Controller
cat > backend/src/controllers/strava.controller.js << 'EOF'
import { stravaService } from '../services/strava.service.js';
import { Activity } from '../models/Activity.js';

export const stravaController = {
  async getAthlete(req, res) {
    try {
      const athlete = await stravaService.getAthlete(req.user.access_token);
      res.json(athlete);
    } catch (error) {
      res.status(500).json({ error: { message: error.message } });
    }
  },

  async getActivities(req, res) {
    try {
      const { page = 1, per_page = 30 } = req.query;
      const activities = await stravaService.getActivities(req.user.access_token, page, per_page);
      res.json(activities);
    } catch (error) {
      res.status(500).json({ error: { message: error.message } });
    }
  },

  async getActivity(req, res) {
    try {
      const { id } = req.params;
      const activity = await stravaService.getActivity(req.user.access_token, id);
      res.json(activity);
    } catch (error) {
      res.status(500).json({ error: { message: error.message } });
    }
  },

  async getStats(req, res) {
    try {
      const stats = await stravaService.getAthleteStats(req.user.access_token, req.user.strava_id);
      res.json(stats);
    } catch (error) {
      res.status(500).json({ error: { message: error.message } });
    }
  },

  async syncActivities(req, res) {
    try {
      const activities = await stravaService.getActivities(req.user.access_token, 1, 50);
      
      const savedActivities = [];
      for (const activity of activities) {
        const activityData = {
          user_id: req.user.id,
          strava_activity_id: activity.id,
          name: activity.name,
          type: activity.type,
          distance: activity.distance,
          moving_time: activity.moving_time,
          elapsed_time: activity.elapsed_time,
          total_elevation_gain: activity.total_elevation_gain,
          start_date: activity.start_date,
          start_latlng: activity.start_latlng,
          end_latlng: activity.end_latlng,
          summary_polyline: activity.map?.summary_polyline,
          average_speed: activity.average_speed,
          max_speed: activity.max_speed,
          average_heartrate: activity.average_heartrate,
          max_heartrate: activity.max_heartrate,
          kudos_count: activity.kudos_count,
        };
        
        const saved = await Activity.create(activityData);
        savedActivities.push(saved);
      }

      res.json({ 
        message: 'Activities synced successfully', 
        count: savedActivities.length,
        activities: savedActivities 
      });
    } catch (error) {
      res.status(500).json({ error: { message: error.message } });
    }
  }
};
EOF

# User Controller
cat > backend/src/controllers/user.controller.js << 'EOF'
import { userService } from '../services/user.service.js';
import { Connection } from '../models/Connection.js';

export const userController = {
  async search(req, res) {
    try {
      const { q } = req.query;
      if (!q) {
        return res.status(400).json({ error: { message: 'Search query required' } });
      }

      const users = await userService.searchUsers(q);
      res.json(users);
    } catch (error) {
      res.status(500).json({ error: { message: error.message } });
    }
  },

  async getProfile(req, res) {
    try {
      const { id } = req.params;
      const user = await userService.getUserProfile(id);
      res.json(user);
    } catch (error) {
      res.status(404).json({ error: { message: 'User not found' } });
    }
  },

  async getActivities(req, res) {
    try {
      const { id } = req.params;
      const { limit = 20, offset = 0 } = req.query;
      const activities = await userService.getUserActivities(id, limit, offset);
      res.json(activities);
    } catch (error) {
      res.status(500).json({ error: { message: error.message } });
    }
  },

  async getStats(req, res) {
    try {
      const { id } = req.params;
      const { start_date, end_date } = req.query;
      
      const startDate = start_date || new Date(Date.now() - 30 * 24 * 60 * 60 * 1000);
      const endDate = end_date || new Date();
      
      const stats = await userService.getUserStats(id, startDate, endDate);
      res.json(stats);
    } catch (error) {
      res.status(500).json({ error: { message: error.message } });
    }
  },

  async getConnections(req, res) {
    try {
      const connections = await Connection.findByUserId(req.user.id);
      res.json(connections);
    } catch (error) {
      res.status(500).json({ error: { message: error.message } });
    }
  },

  async getPendingRequests(req, res) {
    try {
      const pending = await Connection.findPending(req.user.id);
      res.json(pending);
    } catch (error) {
      res.status(500).json({ error: { message: error.message } });
    }
  },

  async sendConnectionRequest(req, res) {
    try {
      const { user_id } = req.body;
      
      if (user_id === req.user.id) {
        return res.status(400).json({ error: { message: 'Cannot connect to yourself' } });
      }

      const connection = await Connection.create(req.user.id, user_id);
      res.status(201).json(connection);
    } catch (error) {
      res.status(500).json({ error: { message: error.message } });
    }
  },

  async acceptConnection(req, res) {
    try {
      const { id } = req.params;
      const connection = await Connection.accept(id);
      res.json(connection);
    } catch (error) {
      res.status(500).json({ error: { message: error.message } });
    }
  },

  async removeConnection(req, res) {
    try {
      const { id } = req.params;
      await Connection.delete(id);
      res.json({ message: 'Connection removed successfully' });
    } catch (error) {
      res.status(500).json({ error: { message: error.message } });
    }
  }
};
EOF

# Compare Controller
cat > backend/src/controllers/compare.controller.js << 'EOF'
import { compareService } from '../services/compare.service.js';

export const compareController = {
  async compareUsers(req, res) {
    try {
      const { user_ids, start_date, end_date } = req.body;
      
      if (!user_ids || !Array.isArray(user_ids) || user_ids.length < 2) {
        return res.status(400).json({ error: { message: 'At least 2 user IDs required' } });
      }

      const startDate = start_date || new Date(Date.now() - 7 * 24 * 60 * 60 * 1000);
      const endDate = end_date || new Date();

      const comparison = await compareService.compareUsers(user_ids, startDate, endDate);
      res.json(comparison);
    } catch (error) {
      res.status(500).json({ error: { message: error.message } });
    }
  },

  async getLeaderboard(req, res) {
    try {
      const { start_date, end_date, metric = 'distance', type } = req.query;
      
      const startDate = start_date || new Date(Date.now() - 7 * 24 * 60 * 60 * 1000);
      const endDate = end_date || new Date();

      const leaderboard = await compareService.getLeaderboard(startDate, endDate, metric, type);
      res.json(leaderboard);
    } catch (error) {
      res.status(500).json({ error: { message: error.message } });
    }
  }
};
EOF

echo "✅ Controllers created"

echo "📦 Creating routes..."

# Auth Routes
cat > backend/src/routes/auth.routes.js << 'EOF'
import express from 'express';
import { authController } from '../controllers/auth.controller.js';
import { authenticate, optionalAuth } from '../middleware/auth.middleware.js';

const router = express.Router();

router.get('/strava', authController.getAuthUrl);
router.get('/callback', authController.handleCallback);
router.get('/status', optionalAuth, authController.getStatus);
router.post('/logout', authController.logout);
router.get('/me', authenticate, authController.getMe);

export default router;
EOF

# Strava Routes
cat > backend/src/routes/strava.routes.js << 'EOF'
import express from 'express';
import { stravaController } from '../controllers/strava.controller.js';
import { authenticate } from '../middleware/auth.middleware.js';

const router = express.Router();

router.use(authenticate);

router.get('/athlete', stravaController.getAthlete);
router.get('/activities', stravaController.getActivities);
router.get('/activity/:id', stravaController.getActivity);
router.get('/stats', stravaController.getStats);
router.post('/sync', stravaController.syncActivities);

export default router;
EOF

# User Routes
cat > backend/src/routes/user.routes.js << 'EOF'
import express from 'express';
import { userController } from '../controllers/user.controller.js';
import { authenticate } from '../middleware/auth.middleware.js';

const router = express.Router();

router.use(authenticate);

router.get('/search', userController.search);
router.get('/connections', userController.getConnections);
router.get('/connections/pending', userController.getPendingRequests);
router.post('/connections/request', userController.sendConnectionRequest);
router.put('/connections/:id/accept', userController.acceptConnection);
router.delete('/connections/:id', userController.removeConnection);
router.get('/:id', userController.getProfile);
router.get('/:id/activities', userController.getActivities);
router.get('/:id/stats', userController.getStats);

export default router;
EOF

# Compare Routes
cat > backend/src/routes/compare.routes.js << 'EOF'
import express from 'express';
import { compareController } from '../controllers/compare.controller.js';
import { authenticate } from '../middleware/auth.middleware.js';

const router = express.Router();

router.use(authenticate);

router.post('/users', compareController.compareUsers);
router.get('/leaderboard', compareController.getLeaderboard);

export default router;
EOF

echo "✅ Routes created"

# Utils
cat > backend/src/utils/polyline.js << 'EOF'
import polyline from '@mapbox/polyline';

export const decodePolyline = (encoded) => {
  if (!encoded) return null;
  return polyline.decode(encoded);
};

export const encodePolyline = (coordinates) => {
  if (!coordinates) return null;
  return polyline.encode(coordinates);
};
EOF

cat > backend/src/utils/tokenRefresh.js << 'EOF'
import { stravaService } from '../services/strava.service.js';
import { User } from '../models/User.js';

export const refreshTokenIfNeeded = async (user) => {
  const now = new Date();
  const expiresAt = new Date(user.token_expires_at);
  
  if (expiresAt <= now) {
    const tokenData = await stravaService.refreshToken(user.refresh_token);
    const updatedUser = await User.updateTokens(
      user.id,
      tokenData.access_token,
      tokenData.refresh_token,
      new Date(tokenData.expires_at * 1000)
    );
    return updatedUser;
  }
  
  return user;
};
EOF

echo "✅ Utils created"

echo "🎉 Backend controllers and routes completed!"

