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
