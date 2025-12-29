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
