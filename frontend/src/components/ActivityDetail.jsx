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
