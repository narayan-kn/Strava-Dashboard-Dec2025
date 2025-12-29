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
