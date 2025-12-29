#!/bin/bash

echo "📦 Creating remaining components..."

# Activity Detail Component
cat > frontend/src/components/ActivityDetail.jsx << 'EOF'
import React, { useState, useEffect } from 'react';
import { useParams, useNavigate } from 'react-router-dom';
import Navigation from './Navigation';
import ActivityMap from './ActivityMap';
import { stravaAPI } from '../services/api';
import { formatDistance, formatDuration, formatPace, formatSpeed, formatDateTime, formatElevation } from '../utils/formatters';

const ActivityDetail = () => {
  const { id } = useParams();
  const navigate = useNavigate();
  const [activity, setActivity] = useState(null);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    loadActivity();
  }, [id]);

  const loadActivity = async () => {
    try {
      setLoading(true);
      const response = await stravaAPI.getActivity(id);
      setActivity(response.data);
    } catch (error) {
      console.error('Failed to load activity:', error);
    } finally {
      setLoading(false);
    }
  };

  if (loading) {
    return (
      <div className="min-h-screen bg-gray-50">
        <Navigation />
        <div className="container mx-auto px-4 py-8">
          <div className="text-center">Loading activity...</div>
        </div>
      </div>
    );
  }

  if (!activity) {
    return (
      <div className="min-h-screen bg-gray-50">
        <Navigation />
        <div className="container mx-auto px-4 py-8">
          <div className="text-center text-red-500">Activity not found</div>
        </div>
      </div>
    );
  }

  return (
    <div className="min-h-screen bg-gray-50">
      <Navigation />
      
      <div className="container mx-auto px-4 py-8">
        <button
          onClick={() => navigate('/dashboard')}
          className="mb-4 text-strava hover:text-strava-dark"
        >
          ← Back to Dashboard
        </button>

        <div className="bg-white rounded-lg shadow-lg p-6 mb-6">
          <h1 className="text-3xl font-bold text-gray-800 mb-2">{activity.name}</h1>
          <p className="text-gray-600 mb-4">{formatDateTime(activity.start_date)}</p>

          <div className="grid grid-cols-2 md:grid-cols-4 gap-6">
            <div>
              <div className="text-gray-500 text-sm">Distance</div>
              <div className="text-2xl font-bold text-gray-800">{formatDistance(activity.distance)}</div>
            </div>
            <div>
              <div className="text-gray-500 text-sm">Moving Time</div>
              <div className="text-2xl font-bold text-gray-800">{formatDuration(activity.moving_time)}</div>
            </div>
            <div>
              <div className="text-gray-500 text-sm">Avg Pace</div>
              <div className="text-2xl font-bold text-gray-800">{formatPace(activity.average_speed)}</div>
            </div>
            <div>
              <div className="text-gray-500 text-sm">Elevation Gain</div>
              <div className="text-2xl font-bold text-gray-800">{formatElevation(activity.total_elevation_gain)}</div>
            </div>
          </div>

          {activity.average_heartrate && (
            <div className="mt-6 grid grid-cols-2 md:grid-cols-4 gap-6">
              <div>
                <div className="text-gray-500 text-sm">Avg Heart Rate</div>
                <div className="text-xl font-bold text-gray-800">{Math.round(activity.average_heartrate)} bpm</div>
              </div>
              <div>
                <div className="text-gray-500 text-sm">Max Heart Rate</div>
                <div className="text-xl font-bold text-gray-800">{Math.round(activity.max_heartrate)} bpm</div>
              </div>
              <div>
                <div className="text-gray-500 text-sm">Max Speed</div>
                <div className="text-xl font-bold text-gray-800">{formatSpeed(activity.max_speed)}</div>
              </div>
              <div>
                <div className="text-gray-500 text-sm">Kudos</div>
                <div className="text-xl font-bold text-gray-800">👍 {activity.kudos_count || 0}</div>
              </div>
            </div>
          )}
        </div>

        <div className="bg-white rounded-lg shadow-lg p-6">
          <h2 className="text-2xl font-bold text-gray-800 mb-4">Route Map</h2>
          <ActivityMap activity={activity} height="600px" />
        </div>
      </div>
    </div>
  );
};

export default ActivityDetail;
EOF

# Comparison View Component
cat > frontend/src/components/ComparisonView.jsx << 'EOF'
import React, { useState, useEffect } from 'react';
import Navigation from './Navigation';
import { compareAPI, userAPI } from '../services/api';
import { formatDistance, formatDuration, formatElevation } from '../utils/formatters';

const ComparisonView = () => {
  const [connections, setConnections] = useState([]);
  const [selectedUsers, setSelectedUsers] = useState([]);
  const [comparison, setComparison] = useState(null);
  const [loading, setLoading] = useState(false);

  useEffect(() => {
    loadConnections();
  }, []);

  const loadConnections = async () => {
    try {
      const response = await userAPI.getConnections();
      setConnections(response.data);
    } catch (error) {
      console.error('Failed to load connections:', error);
    }
  };

  const handleCompare = async () => {
    if (selectedUsers.length < 2) {
      alert('Please select at least 2 users to compare');
      return;
    }

    try {
      setLoading(true);
      const startDate = new Date(Date.now() - 7 * 24 * 60 * 60 * 1000);
      const endDate = new Date();
      const response = await compareAPI.compareUsers(selectedUsers, startDate, endDate);
      setComparison(response.data);
    } catch (error) {
      console.error('Comparison failed:', error);
    } finally {
      setLoading(false);
    }
  };

  const toggleUser = (userId) => {
    setSelectedUsers(prev =>
      prev.includes(userId)
        ? prev.filter(id => id !== userId)
        : [...prev, userId]
    );
  };

  return (
    <div className="min-h-screen bg-gray-50">
      <Navigation />
      
      <div className="container mx-auto px-4 py-8">
        <h1 className="text-3xl font-bold text-gray-800 mb-6">Compare Athletes</h1>

        <div className="bg-white rounded-lg shadow p-6 mb-6">
          <h2 className="text-xl font-bold text-gray-800 mb-4">Select Users to Compare</h2>
          <div className="grid grid-cols-1 md:grid-cols-3 gap-4 mb-4">
            {connections.map((conn) => (
              <div
                key={conn.connected_user_id}
                onClick={() => toggleUser(conn.connected_user_id)}
                className={`p-4 border-2 rounded-lg cursor-pointer transition ${
                  selectedUsers.includes(conn.connected_user_id)
                    ? 'border-strava bg-orange-50'
                    : 'border-gray-200 hover:border-gray-300'
                }`}
              >
                <div className="flex items-center space-x-3">
                  {conn.profile_picture && (
                    <img src={conn.profile_picture} alt={conn.username} className="w-10 h-10 rounded-full" />
                  )}
                  <div>
                    <div className="font-semibold">{conn.first_name} {conn.last_name}</div>
                    <div className="text-sm text-gray-500">@{conn.username}</div>
                  </div>
                </div>
              </div>
            ))}
          </div>

          <button
            onClick={handleCompare}
            disabled={selectedUsers.length < 2 || loading}
            className="px-6 py-2 bg-strava hover:bg-strava-dark text-white rounded-lg disabled:opacity-50"
          >
            {loading ? 'Comparing...' : 'Compare Selected Users'}
          </button>
        </div>

        {comparison && (
          <div className="bg-white rounded-lg shadow p-6">
            <h2 className="text-xl font-bold text-gray-800 mb-4">Comparison Results (Last 7 Days)</h2>
            <div className="overflow-x-auto">
              <table className="w-full">
                <thead>
                  <tr className="border-b">
                    <th className="text-left py-3 px-4">Athlete</th>
                    <th className="text-left py-3 px-4">Distance</th>
                    <th className="text-left py-3 px-4">Time</th>
                    <th className="text-left py-3 px-4">Elevation</th>
                    <th className="text-left py-3 px-4">Activities</th>
                  </tr>
                </thead>
                <tbody>
                  {comparison.map((item) => {
                    const totalStats = item.stats.reduce((acc, stat) => ({
                      distance: acc.distance + parseFloat(stat.total_distance || 0),
                      time: acc.time + parseInt(stat.total_time || 0),
                      elevation: acc.elevation + parseFloat(stat.total_elevation || 0),
                      count: acc.count + parseInt(stat.activity_count || 0),
                    }), { distance: 0, time: 0, elevation: 0, count: 0 });

                    return (
                      <tr key={item.user.id} className="border-b hover:bg-gray-50">
                        <td className="py-3 px-4 font-semibold">
                          {item.user.first_name} {item.user.last_name}
                        </td>
                        <td className="py-3 px-4">{formatDistance(totalStats.distance)}</td>
                        <td className="py-3 px-4">{formatDuration(totalStats.time)}</td>
                        <td className="py-3 px-4">{formatElevation(totalStats.elevation)}</td>
                        <td className="py-3 px-4">{totalStats.count}</td>
                      </tr>
                    );
                  })}
                </tbody>
              </table>
            </div>
          </div>
        )}
      </div>
    </div>
  );
};

export default ComparisonView;
EOF

# Leaderboard Component
cat > frontend/src/components/Leaderboard.jsx << 'EOF'
import React, { useState, useEffect } from 'react';
import Navigation from './Navigation';
import { compareAPI } from '../services/api';
import { formatDistance, formatDuration, formatElevation, formatSpeed } from '../utils/formatters';

const Leaderboard = () => {
  const [leaderboard, setLeaderboard] = useState([]);
  const [metric, setMetric] = useState('distance');
  const [period, setPeriod] = useState('week');
  const [loading, setLoading] = useState(false);

  useEffect(() => {
    loadLeaderboard();
  }, [metric, period]);

  const loadLeaderboard = async () => {
    try {
      setLoading(true);
      const now = new Date();
      let startDate;
      
      switch (period) {
        case 'week':
          startDate = new Date(now.getTime() - 7 * 24 * 60 * 60 * 1000);
          break;
        case 'month':
          startDate = new Date(now.getTime() - 30 * 24 * 60 * 60 * 1000);
          break;
        case 'year':
          startDate = new Date(now.getTime() - 365 * 24 * 60 * 60 * 1000);
          break;
        default:
          startDate = new Date(now.getTime() - 7 * 24 * 60 * 60 * 1000);
      }

      const response = await compareAPI.getLeaderboard(startDate, now, metric);
      setLeaderboard(response.data);
    } catch (error) {
      console.error('Failed to load leaderboard:', error);
    } finally {
      setLoading(false);
    }
  };

  const getMedalEmoji = (rank) => {
    if (rank === 0) return '🥇';
    if (rank === 1) return '🥈';
    if (rank === 2) return '🥉';
    return '';
  };

  const formatMetricValue = (value, metricType) => {
    switch (metricType) {
      case 'distance':
        return formatDistance(value);
      case 'elevation':
        return formatElevation(value);
      case 'speed':
        return formatSpeed(value);
      case 'activities':
        return value;
      default:
        return value;
    }
  };

  return (
    <div className="min-h-screen bg-gray-50">
      <Navigation />
      
      <div className="container mx-auto px-4 py-8">
        <h1 className="text-3xl font-bold text-gray-800 mb-6">Leaderboard</h1>

        <div className="bg-white rounded-lg shadow p-6 mb-6">
          <div className="flex flex-wrap gap-4">
            <div>
              <label className="block text-sm font-medium text-gray-700 mb-2">Period</label>
              <select
                value={period}
                onChange={(e) => setPeriod(e.target.value)}
                className="px-4 py-2 border border-gray-300 rounded-lg focus:ring-2 focus:ring-strava"
              >
                <option value="week">This Week</option>
                <option value="month">This Month</option>
                <option value="year">This Year</option>
              </select>
            </div>

            <div>
              <label className="block text-sm font-medium text-gray-700 mb-2">Metric</label>
              <select
                value={metric}
                onChange={(e) => setMetric(e.target.value)}
                className="px-4 py-2 border border-gray-300 rounded-lg focus:ring-2 focus:ring-strava"
              >
                <option value="distance">Distance</option>
                <option value="elevation">Elevation</option>
                <option value="activities">Activity Count</option>
                <option value="speed">Average Speed</option>
              </select>
            </div>
          </div>
        </div>

        <div className="bg-white rounded-lg shadow">
          {loading ? (
            <div className="p-8 text-center">Loading leaderboard...</div>
          ) : (
            <div className="overflow-x-auto">
              <table className="w-full">
                <thead className="bg-gray-50">
                  <tr>
                    <th className="text-left py-4 px-6 font-semibold text-gray-700">Rank</th>
                    <th className="text-left py-4 px-6 font-semibold text-gray-700">Athlete</th>
                    <th className="text-left py-4 px-6 font-semibold text-gray-700">
                      {metric.charAt(0).toUpperCase() + metric.slice(1)}
                    </th>
                    <th className="text-left py-4 px-6 font-semibold text-gray-700">Activities</th>
                  </tr>
                </thead>
                <tbody>
                  {leaderboard.map((athlete, index) => (
                    <tr key={athlete.id} className="border-b hover:bg-gray-50">
                      <td className="py-4 px-6">
                        <span className="text-2xl">{getMedalEmoji(index)}</span>
                        <span className="ml-2 font-semibold">{index + 1}</span>
                      </td>
                      <td className="py-4 px-6">
                        <div className="flex items-center space-x-3">
                          {athlete.profile_picture && (
                            <img
                              src={athlete.profile_picture}
                              alt={athlete.username}
                              className="w-10 h-10 rounded-full"
                            />
                          )}
                          <div>
                            <div className="font-semibold">{athlete.first_name} {athlete.last_name}</div>
                            <div className="text-sm text-gray-500">@{athlete.username}</div>
                          </div>
                        </div>
                      </td>
                      <td className="py-4 px-6 font-semibold text-lg">
                        {formatMetricValue(
                          metric === 'distance' ? athlete.total_distance :
                          metric === 'elevation' ? athlete.total_elevation :
                          metric === 'speed' ? athlete.avg_speed :
                          athlete.activity_count,
                          metric
                        )}
                      </td>
                      <td className="py-4 px-6">{athlete.activity_count}</td>
                    </tr>
                  ))}
                </tbody>
              </table>
            </div>
          )}
        </div>
      </div>
    </div>
  );
};

export default Leaderboard;
EOF

# Friends Component
cat > frontend/src/components/Friends.jsx << 'EOF'
import React, { useState, useEffect } from 'react';
import Navigation from './Navigation';
import { userAPI } from '../services/api';

const Friends = () => {
  const [connections, setConnections] = useState([]);
  const [pendingRequests, setPendingRequests] = useState([]);
  const [searchQuery, setSearchQuery] = useState('');
  const [searchResults, setSearchResults] = useState([]);
  const [loading, setLoading] = useState(false);

  useEffect(() => {
    loadData();
  }, []);

  const loadData = async () => {
    try {
      const [connectionsRes, pendingRes] = await Promise.all([
        userAPI.getConnections(),
        userAPI.getPendingRequests(),
      ]);
      setConnections(connectionsRes.data);
      setPendingRequests(pendingRes.data);
    } catch (error) {
      console.error('Failed to load data:', error);
    }
  };

  const handleSearch = async () => {
    if (!searchQuery.trim()) return;

    try {
      setLoading(true);
      const response = await userAPI.search(searchQuery);
      setSearchResults(response.data);
    } catch (error) {
      console.error('Search failed:', error);
    } finally {
      setLoading(false);
    }
  };

  const handleSendRequest = async (userId) => {
    try {
      await userAPI.sendConnectionRequest(userId);
      alert('Connection request sent!');
      setSearchResults([]);
      setSearchQuery('');
    } catch (error) {
      console.error('Failed to send request:', error);
      alert('Failed to send connection request');
    }
  };

  const handleAcceptRequest = async (requestId) => {
    try {
      await userAPI.acceptConnection(requestId);
      await loadData();
    } catch (error) {
      console.error('Failed to accept request:', error);
    }
  };

  const handleRemoveConnection = async (connectionId) => {
    if (!confirm('Are you sure you want to remove this connection?')) return;

    try {
      await userAPI.removeConnection(connectionId);
      await loadData();
    } catch (error) {
      console.error('Failed to remove connection:', error);
    }
  };

  return (
    <div className="min-h-screen bg-gray-50">
      <Navigation />
      
      <div className="container mx-auto px-4 py-8">
        <h1 className="text-3xl font-bold text-gray-800 mb-6">Friends</h1>

        {/* Search Users */}
        <div className="bg-white rounded-lg shadow p-6 mb-6">
          <h2 className="text-xl font-bold text-gray-800 mb-4">Search Users</h2>
          <div className="flex gap-2">
            <input
              type="text"
              value={searchQuery}
              onChange={(e) => setSearchQuery(e.target.value)}
              onKeyPress={(e) => e.key === 'Enter' && handleSearch()}
              placeholder="Search by name..."
              className="flex-1 px-4 py-2 border border-gray-300 rounded-lg focus:ring-2 focus:ring-strava"
            />
            <button
              onClick={handleSearch}
              disabled={loading}
              className="px-6 py-2 bg-strava hover:bg-strava-dark text-white rounded-lg disabled:opacity-50"
            >
              🔍 Search
            </button>
          </div>

          {searchResults.length > 0 && (
            <div className="mt-4 space-y-2">
              {searchResults.map((user) => (
                <div key={user.id} className="flex items-center justify-between p-3 border rounded-lg">
                  <div className="flex items-center space-x-3">
                    {user.profile_picture && (
                      <img src={user.profile_picture} alt={user.username} className="w-10 h-10 rounded-full" />
                    )}
                    <div>
                      <div className="font-semibold">{user.first_name} {user.last_name}</div>
                      <div className="text-sm text-gray-500">@{user.username}</div>
                    </div>
                  </div>
                  <button
                    onClick={() => handleSendRequest(user.id)}
                    className="px-4 py-2 bg-strava hover:bg-strava-dark text-white rounded-lg text-sm"
                  >
                    Connect
                  </button>
                </div>
              ))}
            </div>
          )}
        </div>

        {/* Pending Requests */}
        {pendingRequests.length > 0 && (
          <div className="bg-white rounded-lg shadow p-6 mb-6">
            <h2 className="text-xl font-bold text-gray-800 mb-4">Pending Requests ({pendingRequests.length})</h2>
            <div className="space-y-3">
              {pendingRequests.map((request) => (
                <div key={request.id} className="flex items-center justify-between p-4 border rounded-lg">
                  <div className="flex items-center space-x-3">
                    {request.profile_picture && (
                      <img src={request.profile_picture} alt={request.username} className="w-12 h-12 rounded-full" />
                    )}
                    <div>
                      <div className="font-semibold">{request.first_name} {request.last_name}</div>
                      <div className="text-sm text-gray-500">@{request.username}</div>
                    </div>
                  </div>
                  <div className="flex gap-2">
                    <button
                      onClick={() => handleAcceptRequest(request.id)}
                      className="px-4 py-2 bg-green-500 hover:bg-green-600 text-white rounded-lg"
                    >
                      Accept
                    </button>
                    <button
                      onClick={() => handleRemoveConnection(request.id)}
                      className="px-4 py-2 bg-red-500 hover:bg-red-600 text-white rounded-lg"
                    >
                      Decline
                    </button>
                  </div>
                </div>
              ))}
            </div>
          </div>
        )}

        {/* My Connections */}
        <div className="bg-white rounded-lg shadow p-6">
          <h2 className="text-xl font-bold text-gray-800 mb-4">My Connections ({connections.length})</h2>
          <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
            {connections.map((conn) => (
              <div key={conn.id} className="p-4 border rounded-lg hover:shadow-md transition">
                <div className="flex items-center justify-between">
                  <div className="flex items-center space-x-3">
                    {conn.profile_picture && (
                      <img src={conn.profile_picture} alt={conn.username} className="w-12 h-12 rounded-full" />
                    )}
                    <div>
                      <div className="font-semibold">{conn.first_name} {conn.last_name}</div>
                      <div className="text-sm text-gray-500">@{conn.username}</div>
                    </div>
                  </div>
                  <button
                    onClick={() => handleRemoveConnection(conn.id)}
                    className="px-3 py-1 text-sm bg-gray-200 hover:bg-gray-300 rounded-lg"
                  >
                    Remove
                  </button>
                </div>
              </div>
            ))}
          </div>
        </div>
      </div>
    </div>
  );
};

export default Friends;
EOF

echo "✅ All components created successfully!"

# Create README
cat > README.md << 'EOF'
# Strava Dashboard - Multi-User Fitness Tracking Application

A comprehensive web application that connects to Strava accounts and displays various metrics including recent activities, statistics, trends, personal records, and interactive maps showing activity locations and routes. The application supports multiple users and provides comparison capabilities.

## Features

- 🏃 **Activity Tracking**: View all your Strava activities with detailed metrics
- 🗺️ **Interactive Maps**: See your routes on beautiful interactive maps using Leaflet
- 📊 **Statistics Dashboard**: Track your progress with comprehensive stats
- 👥 **Multi-User Support**: Connect with friends and compare performance
- 🏆 **Leaderboards**: Compete with others on various metrics
- 🔄 **Real-time Sync**: Sync your latest activities from Strava
- 📱 **Responsive Design**: Works perfectly on desktop, tablet, and mobile

## Technology Stack

### Backend
- Node.js & Express.js
- PostgreSQL database
- Strava OAuth authentication
- RESTful API architecture

### Frontend
- React 18 with Hooks
- React Router for navigation
- Leaflet for interactive maps
- Recharts for data visualization
- Tailwind CSS for styling
- Axios for API calls

## Prerequisites

- Node.js v18 or higher
- PostgreSQL database
- Strava API credentials (Client ID & Secret)
- npm or yarn

## Installation

### 1. Clone the repository
```bash
git clone <repository-url>
cd strava-dashboard
```

### 2. Set up the database
```bash
# Create PostgreSQL database
createdb strava_dashboard
```

### 3. Configure Backend
```bash
cd backend
cp .env.example .env
# Edit .env with your configuration
npm install
```

### 4. Configure Frontend
```bash
cd frontend
npm install
```

### 5. Get Strava API Credentials
1. Go to https://www.strava.com/settings/api
2. Create a new application
3. Copy Client ID and Client Secret
4. Set Authorization Callback Domain to: `localhost:5000`

### 6. Update Environment Variables

Backend `.env`:
```
PORT=5000
DATABASE_URL=postgresql://username:password@localhost:5432/strava_dashboard
STRAVA_CLIENT_ID=your_client_id
STRAVA_CLIENT_SECRET=your_client_secret
STRAVA_REDIRECT_URI=http://localhost:5000/api/auth/callback
SESSION_SECRET=your_random_secret
JWT_SECRET=your_jwt_secret
FRONTEND_URL=http://localhost:3000
NODE_ENV=development
```

## Running the Application

### Development Mode

Terminal 1 - Backend:
```bash
cd backend
npm run dev
```

Terminal 2 - Frontend:
```bash
cd frontend
npm run dev
```

The application will be available at:
- Frontend: http://localhost:3000
- Backend API: http://localhost:5000

## API Endpoints

### Authentication
- `GET /api/auth/strava` - Get Strava OAuth URL
- `GET /api/auth/callback` - Handle OAuth callback
- `GET /api/auth/status` - Check authentication status
- `POST /api/auth/logout` - Logout user
- `GET /api/auth/me` - Get current user

### Strava Data
- `GET /api/strava/athlete` - Get athlete profile
- `GET /api/strava/activities` - Get activities (paginated)
- `GET /api/strava/activity/:id` - Get activity details
- `GET /api/strava/stats` - Get athlete statistics
- `POST /api/strava/sync` - Sync activities from Strava

### Users
- `GET /api/users/search` - Search users
- `GET /api/users/:id` - Get user profile
- `GET /api/users/:id/activities` - Get user activities
- `GET /api/users/:id/stats` - Get user statistics
- `GET /api/users/connections` - Get connections
- `POST /api/users/connections/request` - Send connection request
- `PUT /api/users/connections/:id/accept` - Accept connection
- `DELETE /api/users/connections/:id` - Remove connection

### Comparison
- `POST /api/compare/users` - Compare multiple users
- `GET /api/compare/leaderboard` - Get leaderboard

## Project Structure

```
strava-dashboard/
├── backend/
│   ├── src/
│   │   ├── config/          # Database & Strava config
│   │   ├── controllers/     # Request handlers
│   │   ├── middleware/      # Auth & validation
│   │   ├── models/          # Database models
│   │   ├── routes/          # API routes
│   │   ├── services/        # Business logic
│   │   ├── utils/           # Helper functions
│   │   └── server.js        # Express app
│   └── package.json
├── frontend/
│   ├── src/
│   │   ├── components/      # React components
│   │   ├── contexts/        # React contexts
│   │   ├── services/        # API client
│   │   ├── utils/           # Helper functions
│   │   ├── App.jsx          # Main app component
│   │   └── main.jsx         # Entry point
│   └── package.json
└── README.md
```

## Usage

1. **Login**: Click "Login with Strava" and authorize the application
2. **Sync Activities**: Click the sync button to import your Strava activities
3. **View Dashboard**: See your recent activities, stats, and maps
4. **Connect with Friends**: Search for other users and send connection requests
5. **Compare Performance**: Select friends to compare your stats
6. **Check Leaderboards**: See how you rank against others

## Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

## License

MIT License

## Support

For issues and questions, please open an issue on GitHub.
EOF

echo "✅ README created"
echo "🎉 Application build complete!"

