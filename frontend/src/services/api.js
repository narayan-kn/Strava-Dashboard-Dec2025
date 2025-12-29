import axios from 'axios';

const API_URL = import.meta.env.VITE_API_URL || 'http://localhost:5000';

const api = axios.create({
  baseURL: `${API_URL}/api`,
  withCredentials: true,
});

api.interceptors.request.use((config) => {
  const token = localStorage.getItem('token');
  if (token) {
    config.headers.Authorization = `Bearer ${token}`;
  }
  return config;
});

export const authAPI = {
  getAuthUrl: () => api.get('/auth/strava'),
  getStatus: () => api.get('/auth/status'),
  logout: () => api.post('/auth/logout'),
  getMe: () => api.get('/auth/me'),
};

export const stravaAPI = {
  getAthlete: () => api.get('/strava/athlete'),
  getActivities: (page = 1, perPage = 30) => api.get('/strava/activities', { params: { page, per_page: perPage } }),
  getActivitiesFromDB: (page = 1, perPage = 20) => api.get('/strava/activities/db', { params: { page, per_page: perPage } }),
  getCities: () => api.get('/strava/activities/cities'),
  getActivity: (id) => api.get(`/strava/activity/${id}`),
  getStats: () => api.get('/strava/stats'),
  syncActivities: () => api.post('/strava/sync'),
};

export const userAPI = {
  search: (query) => api.get('/users/search', { params: { q: query } }),
  getProfile: (id) => api.get(`/users/${id}`),
  getActivities: (id, limit = 20, offset = 0) => api.get(`/users/${id}/activities`, { params: { limit, offset } }),
  getStats: (id, startDate, endDate) => api.get(`/users/${id}/stats`, { params: { start_date: startDate, end_date: endDate } }),
  getConnections: () => api.get('/users/connections'),
  getPendingRequests: () => api.get('/users/connections/pending'),
  sendConnectionRequest: (userId) => api.post('/users/connections/request', { user_id: userId }),
  acceptConnection: (id) => api.put(`/users/connections/${id}/accept`),
  removeConnection: (id) => api.delete(`/users/connections/${id}`),
};

export const compareAPI = {
  compareUsers: (userIds, startDate, endDate) => api.post('/compare/users', { user_ids: userIds, start_date: startDate, end_date: endDate }),
  getLeaderboard: (startDate, endDate, metric = 'distance', type = null) => 
    api.get('/compare/leaderboard', { params: { start_date: startDate, end_date: endDate, metric, type } }),
};

export default api;
