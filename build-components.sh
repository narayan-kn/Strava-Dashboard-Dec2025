#!/bin/bash

echo "📦 Creating React Components..."

# Private Route Component
cat > frontend/src/components/PrivateRoute.jsx << 'EOF'
import React from 'react';
import { Navigate } from 'react-router-dom';
import { useAuth } from '../contexts/AuthContext';

const PrivateRoute = ({ children }) => {
  const { authenticated, loading } = useAuth();

  if (loading) {
    return (
      <div className="flex items-center justify-center min-h-screen">
        <div className="text-xl">Loading...</div>
      </div>
    );
  }

  return authenticated ? children : <Navigate to="/login" replace />;
};

export default PrivateRoute;
EOF

# Login Component
cat > frontend/src/components/Login.jsx << 'EOF'
import React, { useEffect } from 'react';
import { useNavigate } from 'react-router-dom';
import { useAuth } from '../contexts/AuthContext';

const Login = () => {
  const { login, authenticated } = useAuth();
  const navigate = useNavigate();

  useEffect(() => {
    if (authenticated) {
      navigate('/dashboard');
    }
  }, [authenticated, navigate]);

  return (
    <div className="min-h-screen bg-gradient-to-br from-strava to-strava-dark flex items-center justify-center p-4">
      <div className="bg-white rounded-lg shadow-2xl p-8 max-w-md w-full">
        <div className="text-center mb-8">
          <h1 className="text-4xl font-bold text-gray-800 mb-2">🏃 Strava Dashboard</h1>
          <p className="text-gray-600">Track, Compare, and Compete</p>
        </div>

        <div className="space-y-4 mb-8">
          <div className="flex items-center space-x-2">
            <span className="text-green-500">✓</span>
            <span className="text-gray-700">View your activities and stats</span>
          </div>
          <div className="flex items-center space-x-2">
            <span className="text-green-500">✓</span>
            <span className="text-gray-700">See activity routes on interactive maps</span>
          </div>
          <div className="flex items-center space-x-2">
            <span className="text-green-500">✓</span>
            <span className="text-gray-700">Compare performance with friends</span>
          </div>
          <div className="flex items-center space-x-2">
            <span className="text-green-500">✓</span>
            <span className="text-gray-700">Compete on leaderboards</span>
          </div>
        </div>

        <button
          onClick={login}
          className="w-full bg-strava hover:bg-strava-dark text-white font-bold py-3 px-4 rounded-lg transition duration-200 transform hover:scale-105"
        >
          🔗 Login with Strava
        </button>
      </div>
    </div>
  );
};

export default Login;
EOF

# Navigation Component
cat > frontend/src/components/Navigation.jsx << 'EOF'
import React from 'react';
import { Link, useLocation } from 'react-router-dom';
import { useAuth } from '../contexts/AuthContext';

const Navigation = () => {
  const { user, logout } = useAuth();
  const location = useLocation();

  const isActive = (path) => location.pathname === path;

  return (
    <nav className="bg-white shadow-md">
      <div className="container mx-auto px-4">
        <div className="flex items-center justify-between h-16">
          <div className="flex items-center space-x-8">
            <Link to="/dashboard" className="text-2xl font-bold text-strava">
              🏃 Strava Dashboard
            </Link>
            
            <div className="hidden md:flex space-x-4">
              <Link
                to="/dashboard"
                className={`px-3 py-2 rounded-md ${
                  isActive('/dashboard')
                    ? 'bg-strava text-white'
                    : 'text-gray-700 hover:bg-gray-100'
                }`}
              >
                Dashboard
              </Link>
              <Link
                to="/compare"
                className={`px-3 py-2 rounded-md ${
                  isActive('/compare')
                    ? 'bg-strava text-white'
                    : 'text-gray-700 hover:bg-gray-100'
                }`}
              >
                Compare
              </Link>
              <Link
                to="/leaderboard"
                className={`px-3 py-2 rounded-md ${
                  isActive('/leaderboard')
                    ? 'bg-strava text-white'
                    : 'text-gray-700 hover:bg-gray-100'
                }`}
              >
                Leaderboard
              </Link>
              <Link
                to="/friends"
                className={`px-3 py-2 rounded-md ${
                  isActive('/friends')
                    ? 'bg-strava text-white'
                    : 'text-gray-700 hover:bg-gray-100'
                }`}
              >
                Friends
              </Link>
            </div>
          </div>

          <div className="flex items-center space-x-4">
            {user && (
              <div className="flex items-center space-x-2">
                {user.profile_picture && (
                  <img
                    src={user.profile_picture}
                    alt={user.username}
                    className="w-8 h-8 rounded-full"
                  />
                )}
                <span className="text-gray-700">{user.first_name || user.username}</span>
              </div>
            )}
            <button
              onClick={logout}
              className="px-4 py-2 bg-gray-200 hover:bg-gray-300 rounded-md text-gray-700"
            >
              Logout
            </button>
          </div>
        </div>
      </div>
    </nav>
  );
};

export default Navigation;
EOF

# Activity List Component
cat > frontend/src/components/ActivityList.jsx << 'EOF'
import React from 'react';
import { Link } from 'react-router-dom';
import { formatDistance, formatDuration, formatPace, formatDateTime, formatElevation } from '../utils/formatters';
import { getActivityColor } from '../utils/mapHelpers';

const ActivityList = ({ activities, loading }) => {
  if (loading) {
    return <div className="text-center py-8">Loading activities...</div>;
  }

  if (!activities || activities.length === 0) {
    return <div className="text-center py-8 text-gray-500">No activities found</div>;
  }

  return (
    <div className="space-y-4">
      {activities.map((activity) => (
        <Link
          key={activity.id}
          to={`/activity/${activity.strava_activity_id}`}
          className="block bg-white rounded-lg shadow hover:shadow-lg transition p-4"
        >
          <div className="flex items-start justify-between">
            <div className="flex-1">
              <div className="flex items-center space-x-2 mb-2">
                <span
                  className="w-3 h-3 rounded-full"
                  style={{ backgroundColor: getActivityColor(activity.type) }}
                />
                <h3 className="text-lg font-semibold text-gray-800">{activity.name}</h3>
              </div>
              
              <p className="text-sm text-gray-500 mb-3">{formatDateTime(activity.start_date)}</p>
              
              <div className="grid grid-cols-2 md:grid-cols-4 gap-4 text-sm">
                <div>
                  <span className="text-gray-500">Distance</span>
                  <p className="font-semibold">{formatDistance(activity.distance)}</p>
                </div>
                <div>
                  <span className="text-gray-500">Duration</span>
                  <p className="font-semibold">{formatDuration(activity.moving_time)}</p>
                </div>
                <div>
                  <span className="text-gray-500">Pace</span>
                  <p className="font-semibold">{formatPace(activity.average_speed)}</p>
                </div>
                <div>
                  <span className="text-gray-500">Elevation</span>
                  <p className="font-semibold">{formatElevation(activity.total_elevation_gain)}</p>
                </div>
              </div>
            </div>
            
            {activity.average_heartrate && (
              <div className="ml-4 text-right">
                <span className="text-gray-500 text-sm">❤️ Avg HR</span>
                <p className="font-semibold">{Math.round(activity.average_heartrate)} bpm</p>
              </div>
            )}
          </div>
        </Link>
      ))}
    </div>
  );
};

export default ActivityList;
EOF

# Activity Map Component
cat > frontend/src/components/ActivityMap.jsx << 'EOF'
import React, { useEffect } from 'react';
import { MapContainer, TileLayer, Polyline, Marker, Popup, useMap } from 'react-leaflet';
import L from 'leaflet';
import { decodePolyline, getActivityColor, getBounds } from '../utils/mapHelpers';

delete L.Icon.Default.prototype._getIconUrl;
L.Icon.Default.mergeOptions({
  iconRetinaUrl: 'https://cdnjs.cloudflare.com/ajax/libs/leaflet/1.7.1/images/marker-icon-2x.png',
  iconUrl: 'https://cdnjs.cloudflare.com/ajax/libs/leaflet/1.7.1/images/marker-icon.png',
  shadowUrl: 'https://cdnjs.cloudflare.com/ajax/libs/leaflet/1.7.1/images/marker-shadow.png',
});

const FitBounds = ({ coordinates }) => {
  const map = useMap();
  
  useEffect(() => {
    if (coordinates && coordinates.length > 0) {
      const bounds = getBounds(coordinates);
      if (bounds) {
        map.fitBounds(bounds, { padding: [50, 50] });
      }
    }
  }, [coordinates, map]);
  
  return null;
};

const ActivityMap = ({ activity, height = '400px' }) => {
  if (!activity || !activity.summary_polyline) {
    return (
      <div className="bg-gray-100 rounded-lg flex items-center justify-center" style={{ height }}>
        <p className="text-gray-500">No map data available</p>
      </div>
    );
  }

  const coordinates = decodePolyline(activity.summary_polyline);
  
  if (!coordinates || coordinates.length === 0) {
    return (
      <div className="bg-gray-100 rounded-lg flex items-center justify-center" style={{ height }}>
        <p className="text-gray-500">No route data available</p>
      </div>
    );
  }

  const startPoint = coordinates[0];
  const endPoint = coordinates[coordinates.length - 1];
  const color = getActivityColor(activity.type);

  return (
    <div className="rounded-lg overflow-hidden shadow-lg" style={{ height }}>
      <MapContainer
        center={startPoint}
        zoom={13}
        style={{ height: '100%', width: '100%' }}
      >
        <TileLayer
          url="https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png"
          attribution='&copy; <a href="https://www.openstreetmap.org/copyright">OpenStreetMap</a>'
        />
        <Polyline positions={coordinates} color={color} weight={3} />
        <Marker position={startPoint}>
          <Popup>Start</Popup>
        </Marker>
        <Marker position={endPoint}>
          <Popup>End</Popup>
        </Marker>
        <FitBounds coordinates={coordinates} />
      </MapContainer>
    </div>
  );
};

export default ActivityMap;
EOF

echo "✅ Basic components created"

# Dashboard Component
cat > frontend/src/components/Dashboard.jsx << 'EOF'
import React, { useState, useEffect } from 'react';
import Navigation from './Navigation';
import ActivityList from './ActivityList';
import ActivityMap from './ActivityMap';
import { stravaAPI, userAPI } from '../services/api';
import { formatDistance, formatDuration, formatElevation } from '../utils/formatters';

const Dashboard = () => {
  const [activities, setActivities] = useState([]);
  const [stats, setStats] = useState(null);
  const [loading, setLoading] = useState(true);
  const [syncing, setSyncing] = useState(false);

  useEffect(() => {
    loadData();
  }, []);

  const loadData = async () => {
    try {
      setLoading(true);
      const [activitiesRes, statsRes] = await Promise.all([
        stravaAPI.getActivities(1, 20),
        stravaAPI.getStats(),
      ]);
      setActivities(activitiesRes.data);
      setStats(statsRes.data);
    } catch (error) {
      console.error('Failed to load data:', error);
    } finally {
      setLoading(false);
    }
  };

  const handleSync = async () => {
    try {
      setSyncing(true);
      await stravaAPI.syncActivities();
      await loadData();
    } catch (error) {
      console.error('Sync failed:', error);
    } finally {
      setSyncing(false);
    }
  };

  const weekStats = stats?.recent_run_totals || {};

  return (
    <div className="min-h-screen bg-gray-50">
      <Navigation />
      
      <div className="container mx-auto px-4 py-8">
        <div className="flex justify-between items-center mb-6">
          <h1 className="text-3xl font-bold text-gray-800">Dashboard</h1>
          <button
            onClick={handleSync}
            disabled={syncing}
            className="px-4 py-2 bg-strava hover:bg-strava-dark text-white rounded-lg disabled:opacity-50"
          >
            {syncing ? 'Syncing...' : '🔄 Sync Activities'}
          </button>
        </div>

        {/* Quick Stats */}
        <div className="grid grid-cols-1 md:grid-cols-4 gap-4 mb-8">
          <div className="bg-white rounded-lg shadow p-6">
            <div className="text-gray-500 text-sm mb-1">Distance (This Week)</div>
            <div className="text-2xl font-bold text-gray-800">
              {formatDistance(weekStats.distance || 0)}
            </div>
          </div>
          <div className="bg-white rounded-lg shadow p-6">
            <div className="text-gray-500 text-sm mb-1">Time</div>
            <div className="text-2xl font-bold text-gray-800">
              {formatDuration(weekStats.moving_time || 0)}
            </div>
          </div>
          <div className="bg-white rounded-lg shadow p-6">
            <div className="text-gray-500 text-sm mb-1">Elevation</div>
            <div className="text-2xl font-bold text-gray-800">
              {formatElevation(weekStats.elevation_gain || 0)}
            </div>
          </div>
          <div className="bg-white rounded-lg shadow p-6">
            <div className="text-gray-500 text-sm mb-1">Activities</div>
            <div className="text-2xl font-bold text-gray-800">
              {weekStats.count || 0}
            </div>
          </div>
        </div>

        <div className="grid grid-cols-1 lg:grid-cols-3 gap-8">
          {/* Recent Activities */}
          <div className="lg:col-span-2">
            <h2 className="text-2xl font-bold text-gray-800 mb-4">Recent Activities</h2>
            <ActivityList activities={activities} loading={loading} />
          </div>

          {/* Activity Map */}
          <div>
            <h2 className="text-2xl font-bold text-gray-800 mb-4">Latest Activity</h2>
            {activities.length > 0 && (
              <ActivityMap activity={activities[0]} height="500px" />
            )}
          </div>
        </div>
      </div>
    </div>
  );
};

export default Dashboard;
EOF

echo "✅ Dashboard component created"
echo "🎉 Core components completed!"

