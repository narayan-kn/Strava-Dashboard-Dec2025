import React, { useState, useEffect } from 'react';
import Navigation from './Navigation';
import ActivityList from './ActivityList';
import ActivityMap from './ActivityMap';
import { stravaAPI, userAPI } from '../services/api';
import { formatDistance, formatDuration, formatElevation } from '../utils/formatters';

const Dashboard = () => {
  const [activities, setActivities] = useState([]);
  const [stats, setStats] = useState(null);
  const [cities, setCities] = useState([]);
  const [loading, setLoading] = useState(true);
  const [syncing, setSyncing] = useState(false);
  const [selectedPeriod, setSelectedPeriod] = useState('recent'); // recent, ytd, all

  useEffect(() => {
    loadData();
  }, []);

  const loadData = async () => {
    try {
      setLoading(true);
      // Fetch activities from database (includes location data)
      const [activitiesRes, statsRes, citiesRes] = await Promise.all([
        stravaAPI.getActivitiesFromDB(1, 20),
        stravaAPI.getStats(),
        stravaAPI.getCities(),
      ]);
      
      setActivities(activitiesRes.data);
      setStats(statsRes.data);
      setCities(citiesRes.data);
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

  // Get stats based on selected period
  const getPeriodStats = () => {
    if (!stats) return {};
    
    switch (selectedPeriod) {
      case 'recent':
        return {
          data: stats.recent_run_totals || {},
          label: 'Last 4 Weeks'
        };
      case 'ytd':
        return {
          data: stats.ytd_run_totals || {},
          label: 'Year to Date'
        };
      case 'all':
        return {
          data: stats.all_run_totals || {},
          label: 'All Time'
        };
      default:
        return {
          data: stats.recent_run_totals || {},
          label: 'Last 4 Weeks'
        };
    }
  };

  const { data: periodStats, label: periodLabel } = getPeriodStats();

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

        {/* Period Selector */}
        <div className="mb-4 flex gap-2">
          <button
            onClick={() => setSelectedPeriod('recent')}
            className={`px-4 py-2 rounded-lg ${
              selectedPeriod === 'recent'
                ? 'bg-strava text-white'
                : 'bg-white text-gray-700 hover:bg-gray-100'
            }`}
          >
            Last 4 Weeks
          </button>
          <button
            onClick={() => setSelectedPeriod('ytd')}
            className={`px-4 py-2 rounded-lg ${
              selectedPeriod === 'ytd'
                ? 'bg-strava text-white'
                : 'bg-white text-gray-700 hover:bg-gray-100'
            }`}
          >
            Year to Date
          </button>
          <button
            onClick={() => setSelectedPeriod('all')}
            className={`px-4 py-2 rounded-lg ${
              selectedPeriod === 'all'
                ? 'bg-strava text-white'
                : 'bg-white text-gray-700 hover:bg-gray-100'
            }`}
          >
            All Time
          </button>
        </div>

        {/* Quick Stats */}
        <div className="grid grid-cols-1 md:grid-cols-4 gap-4 mb-8">
          <div className="bg-white rounded-lg shadow p-6">
            <div className="text-gray-500 text-sm mb-1">Distance ({periodLabel})</div>
            <div className="text-2xl font-bold text-gray-800">
              {formatDistance((periodStats && periodStats.distance) || 0)}
            </div>
          </div>
          <div className="bg-white rounded-lg shadow p-6">
            <div className="text-gray-500 text-sm mb-1">Time ({periodLabel})</div>
            <div className="text-2xl font-bold text-gray-800">
              {formatDuration((periodStats && periodStats.moving_time) || 0)}
            </div>
          </div>
          <div className="bg-white rounded-lg shadow p-6">
            <div className="text-gray-500 text-sm mb-1">Elevation ({periodLabel})</div>
            <div className="text-2xl font-bold text-gray-800">
              {formatElevation((periodStats && periodStats.elevation_gain) || 0)}
            </div>
          </div>
          <div className="bg-white rounded-lg shadow p-6">
            <div className="text-gray-500 text-sm mb-1">Activities ({periodLabel})</div>
            <div className="text-2xl font-bold text-gray-800">
              {(periodStats && periodStats.count) || 0}
            </div>
          </div>
        </div>

        <div className="grid grid-cols-1 lg:grid-cols-3 gap-8">
          {/* Recent Activities */}
          <div className="lg:col-span-2">
            <h2 className="text-2xl font-bold text-gray-800 mb-4">Recent Activities</h2>
            <ActivityList activities={activities} loading={loading} />
          </div>

          {/* Sidebar */}
          <div className="space-y-8">
            {/* Latest Activity Map */}
            <div>
              <h2 className="text-2xl font-bold text-gray-800 mb-4">Latest Activity</h2>
              {activities.length > 0 && (
                <ActivityMap activity={activities[0]} height="300px" />
              )}
            </div>

            {/* Cities List */}
            <div>
              <h2 className="text-2xl font-bold text-gray-800 mb-4">Cities I've Run In</h2>
              <div className="bg-white rounded-lg shadow p-4 max-h-[800px] overflow-y-auto">
                {cities.length === 0 ? (
                  <p className="text-gray-500 text-center py-4">No cities yet. Sync your activities!</p>
                ) : (
                  <div className="space-y-3">
                    {cities.map((city, index) => (
                      <div key={index} className="border-b border-gray-200 pb-3 last:border-0">
                        <div className="flex items-start justify-between">
                          <div className="flex-1">
                            <div className="font-semibold text-gray-800 flex items-center gap-2">
                              📍 {city.location_city}
                            </div>
                            <div className="text-sm text-gray-500">
                              {city.location_state && `${city.location_state}, `}
                              {city.location_country}
                            </div>
                          </div>
                          <div className="text-right">
                            <div className="text-sm font-semibold text-strava">
                              {city.activity_count} {city.activity_count === 1 ? 'run' : 'runs'}
                            </div>
                            <div className="text-xs text-gray-500">
                              {formatDistance(city.total_distance)}
                            </div>
                          </div>
                        </div>
                      </div>
                    ))}
                  </div>
                )}
              </div>
            </div>
          </div>
        </div>
      </div>
    </div>
  );
};

export default Dashboard;

// Made with Bob
