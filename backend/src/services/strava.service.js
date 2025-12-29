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
