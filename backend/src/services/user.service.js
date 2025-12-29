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
