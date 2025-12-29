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
