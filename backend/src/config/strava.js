import dotenv from 'dotenv';

dotenv.config();

export const stravaConfig = {
  clientId: process.env.STRAVA_CLIENT_ID,
  clientSecret: process.env.STRAVA_CLIENT_SECRET,
  redirectUri: process.env.STRAVA_REDIRECT_URI || 'http://localhost:5000/api/auth/callback',
  authorizationUrl: 'https://www.strava.com/oauth/authorize',
  tokenUrl: 'https://www.strava.com/oauth/token',
  apiBaseUrl: 'https://www.strava.com/api/v3',
  scopes: ['read', 'activity:read', 'activity:read_all'],
};

export const validateStravaConfig = () => {
  const required = ['clientId', 'clientSecret', 'redirectUri'];
  const missing = required.filter(key => !stravaConfig[key]);
  
  if (missing.length > 0) {
    throw new Error(`Missing required Strava configuration: ${missing.join(', ')}`);
  }
  
  console.log('✅ Strava configuration validated');
};

export default stravaConfig;

// Made with Bob
