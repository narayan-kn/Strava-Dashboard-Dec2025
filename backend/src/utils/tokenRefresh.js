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
