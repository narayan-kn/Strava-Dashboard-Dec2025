#!/bin/bash

echo "🎨 Building Frontend Application..."

# Frontend package.json
cat > frontend/package.json << 'EOF'
{
  "name": "strava-dashboard-frontend",
  "version": "1.0.0",
  "type": "module",
  "scripts": {
    "dev": "vite",
    "build": "vite build",
    "preview": "vite preview"
  },
  "dependencies": {
    "react": "^18.2.0",
    "react-dom": "^18.2.0",
    "react-router-dom": "^6.20.0",
    "axios": "^1.6.2",
    "leaflet": "^1.9.4",
    "react-leaflet": "^4.2.1",
    "recharts": "^2.10.3",
    "date-fns": "^3.0.0",
    "@mapbox/polyline": "^1.2.1"
  },
  "devDependencies": {
    "@types/react": "^18.2.43",
    "@types/react-dom": "^18.2.17",
    "@vitejs/plugin-react": "^4.2.1",
    "vite": "^5.0.8",
    "tailwindcss": "^3.3.6",
    "autoprefixer": "^10.4.16",
    "postcss": "^8.4.32"
  }
}
EOF

# Vite config
cat > frontend/vite.config.js << 'EOF'
import { defineConfig } from 'vite';
import react from '@vitejs/plugin-react';

export default defineConfig({
  plugins: [react()],
  server: {
    port: 3000,
    proxy: {
      '/api': {
        target: 'http://localhost:5000',
        changeOrigin: true,
      },
    },
  },
});
EOF

# Tailwind config
cat > frontend/tailwind.config.js << 'EOF'
export default {
  content: ['./index.html', './src/**/*.{js,jsx}'],
  theme: {
    extend: {
      colors: {
        strava: '#FC4C02',
        'strava-dark': '#E34402',
      },
    },
  },
  plugins: [],
};
EOF

cat > frontend/postcss.config.js << 'EOF'
export default {
  plugins: {
    tailwindcss: {},
    autoprefixer: {},
  },
};
EOF

# Index HTML
cat > frontend/index.html << 'EOF'
<!DOCTYPE html>
<html lang="en">
  <head>
    <meta charset="UTF-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1.0" />
    <title>Strava Dashboard</title>
    <link rel="stylesheet" href="https://unpkg.com/leaflet@1.9.4/dist/leaflet.css" />
  </head>
  <body>
    <div id="root"></div>
    <script type="module" src="/src/main.jsx"></script>
  </body>
</html>
EOF

# Main CSS
cat > frontend/src/index.css << 'EOF'
@tailwind base;
@tailwind components;
@tailwind utilities;

body {
  margin: 0;
  font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', 'Roboto', 'Oxygen',
    'Ubuntu', 'Cantarell', 'Fira Sans', 'Droid Sans', 'Helvetica Neue',
    sans-serif;
  -webkit-font-smoothing: antialiased;
  -moz-osx-font-smoothing: grayscale;
}

.leaflet-container {
  height: 100%;
  width: 100%;
}
EOF

# Main entry point
cat > frontend/src/main.jsx << 'EOF'
import React from 'react';
import ReactDOM from 'react-dom/client';
import App from './App';
import './index.css';

ReactDOM.createRoot(document.getElementById('root')).render(
  <React.StrictMode>
    <App />
  </React.StrictMode>
);
EOF

# App component
cat > frontend/src/App.jsx << 'EOF'
import React from 'react';
import { BrowserRouter as Router, Routes, Route, Navigate } from 'react-router-dom';
import { AuthProvider } from './contexts/AuthContext';
import Login from './components/Login';
import Dashboard from './components/Dashboard';
import ActivityDetail from './components/ActivityDetail';
import ComparisonView from './components/ComparisonView';
import Leaderboard from './components/Leaderboard';
import Friends from './components/Friends';
import PrivateRoute from './components/PrivateRoute';

function App() {
  return (
    <AuthProvider>
      <Router>
        <Routes>
          <Route path="/login" element={<Login />} />
          <Route path="/dashboard" element={<PrivateRoute><Dashboard /></PrivateRoute>} />
          <Route path="/activity/:id" element={<PrivateRoute><ActivityDetail /></PrivateRoute>} />
          <Route path="/compare" element={<PrivateRoute><ComparisonView /></PrivateRoute>} />
          <Route path="/leaderboard" element={<PrivateRoute><Leaderboard /></PrivateRoute>} />
          <Route path="/friends" element={<PrivateRoute><Friends /></PrivateRoute>} />
          <Route path="/" element={<Navigate to="/dashboard" replace />} />
        </Routes>
      </Router>
    </AuthProvider>
  );
}

export default App;
EOF

echo "✅ Frontend base files created"

# API Service
cat > frontend/src/services/api.js << 'EOF'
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
EOF

echo "✅ API service created"

# Auth Context
cat > frontend/src/contexts/AuthContext.jsx << 'EOF'
import React, { createContext, useState, useContext, useEffect } from 'react';
import { authAPI } from '../services/api';

const AuthContext = createContext(null);

export const AuthProvider = ({ children }) => {
  const [user, setUser] = useState(null);
  const [loading, setLoading] = useState(true);
  const [authenticated, setAuthenticated] = useState(false);

  useEffect(() => {
    checkAuthStatus();
  }, []);

  const checkAuthStatus = async () => {
    try {
      const urlParams = new URLSearchParams(window.location.search);
      const token = urlParams.get('token');
      
      if (token) {
        localStorage.setItem('token', token);
        window.history.replaceState({}, document.title, window.location.pathname);
      }

      const response = await authAPI.getStatus();
      if (response.data.authenticated) {
        setUser(response.data.user);
        setAuthenticated(true);
      }
    } catch (error) {
      console.error('Auth check failed:', error);
      setAuthenticated(false);
    } finally {
      setLoading(false);
    }
  };

  const login = async () => {
    try {
      const response = await authAPI.getAuthUrl();
      window.location.href = response.data.authUrl;
    } catch (error) {
      console.error('Login failed:', error);
    }
  };

  const logout = async () => {
    try {
      await authAPI.logout();
      localStorage.removeItem('token');
      setUser(null);
      setAuthenticated(false);
    } catch (error) {
      console.error('Logout failed:', error);
    }
  };

  return (
    <AuthContext.Provider value={{ user, authenticated, loading, login, logout, checkAuthStatus }}>
      {children}
    </AuthContext.Provider>
  );
};

export const useAuth = () => {
  const context = useContext(AuthContext);
  if (!context) {
    throw new Error('useAuth must be used within AuthProvider');
  }
  return context;
};
EOF

echo "✅ Auth context created"

echo "📦 Creating utility functions..."

cat > frontend/src/utils/formatters.js << 'EOF'
import { format } from 'date-fns';

export const formatDistance = (meters) => {
  const km = meters / 1000;
  return `${km.toFixed(2)} km`;
};

export const formatDuration = (seconds) => {
  const hours = Math.floor(seconds / 3600);
  const minutes = Math.floor((seconds % 3600) / 60);
  const secs = seconds % 60;
  
  if (hours > 0) {
    return `${hours}h ${minutes}m`;
  }
  return `${minutes}:${secs.toString().padStart(2, '0')}`;
};

export const formatPace = (metersPerSecond) => {
  if (!metersPerSecond) return 'N/A';
  const minutesPerKm = 1000 / (metersPerSecond * 60);
  const minutes = Math.floor(minutesPerKm);
  const seconds = Math.round((minutesPerKm - minutes) * 60);
  return `${minutes}:${seconds.toString().padStart(2, '0')}/km`;
};

export const formatSpeed = (metersPerSecond) => {
  if (!metersPerSecond) return 'N/A';
  const kmPerHour = metersPerSecond * 3.6;
  return `${kmPerHour.toFixed(1)} km/h`;
};

export const formatDate = (dateString) => {
  return format(new Date(dateString), 'MMM dd, yyyy');
};

export const formatDateTime = (dateString) => {
  return format(new Date(dateString), 'MMM dd, yyyy HH:mm');
};

export const formatElevation = (meters) => {
  return `${Math.round(meters)} m`;
};
EOF

cat > frontend/src/utils/mapHelpers.js << 'EOF'
import polyline from '@mapbox/polyline';

export const decodePolyline = (encoded) => {
  if (!encoded) return [];
  return polyline.decode(encoded);
};

export const getActivityColor = (type) => {
  const colors = {
    Run: '#FC4C02',
    Ride: '#3498DB',
    Swim: '#1ABC9C',
    Walk: '#95A5A6',
    Hike: '#16A085',
  };
  return colors[type] || '#FC4C02';
};

export const getBounds = (coordinates) => {
  if (!coordinates || coordinates.length === 0) return null;
  
  const lats = coordinates.map(c => c[0]);
  const lngs = coordinates.map(c => c[1]);
  
  return [
    [Math.min(...lats), Math.min(...lngs)],
    [Math.max(...lats), Math.max(...lngs)],
  ];
};
EOF

echo "✅ Utility functions created"

echo "🎉 Frontend structure created!"
echo "Next: Creating React components..."

