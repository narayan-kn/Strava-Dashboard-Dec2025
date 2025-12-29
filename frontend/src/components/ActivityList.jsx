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
              
              <div className="flex items-center gap-3 text-sm text-gray-500 mb-3">
                <span>{formatDateTime(activity.start_date)}</span>
                {(activity.location_city || activity.location_state || activity.location_country) && (
                  <>
                    <span>•</span>
                    <span className="flex items-center">
                      📍 {[activity.location_city, activity.location_state, activity.location_country]
                        .filter(Boolean)
                        .join(', ')}
                    </span>
                  </>
                )}
              </div>
              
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
