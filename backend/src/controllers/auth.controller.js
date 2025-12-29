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
