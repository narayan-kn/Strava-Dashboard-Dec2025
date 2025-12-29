import { stravaService } from '../services/strava.service.js';
import { Activity } from '../models/Activity.js';
import axios from 'axios';

// Helper function to get location from coordinates using reverse geocoding
async function getLocationFromCoords(lat, lng) {
  try {
    // Using Nominatim (OpenStreetMap) free geocoding API
    const response = await axios.get('https://nominatim.openstreetmap.org/reverse', {
      params: {
        lat,
        lon: lng,
        format: 'json',
      },
      headers: {
        'User-Agent': 'StravaDashboard/1.0'
      }
    });
    
    const address = response.data.address;
    return {
      city: address.city || address.town || address.village || address.hamlet,
      state: address.state,
      country: address.country
    };
  } catch (error) {
    console.error('Geocoding error:', error.message);
    return { city: null, state: null, country: null };
  }
}

export const stravaController = {
  async getAthlete(req, res) {
    try {
      const athlete = await stravaService.getAthlete(req.user.access_token);
      res.json(athlete);
    } catch (error) {
      res.status(500).json({ error: { message: error.message } });
    }
  },

  async getActivities(req, res) {
    try {
      const { page = 1, per_page = 30 } = req.query;
      const activities = await stravaService.getActivities(req.user.access_token, page, per_page);
      res.json(activities);
    } catch (error) {
      res.status(500).json({ error: { message: error.message } });
    }
  },

  async getActivity(req, res) {
    try {
      const { id } = req.params;
      const activity = await stravaService.getActivity(req.user.access_token, id);
      res.json(activity);
    } catch (error) {
      res.status(500).json({ error: { message: error.message } });
    }
  },

  async getStats(req, res) {
    try {
      const stats = await stravaService.getAthleteStats(req.user.access_token, req.user.strava_id);
      res.json(stats);
    } catch (error) {
      res.status(500).json({ error: { message: error.message } });
    }
  },

  async getActivitiesFromDB(req, res) {
    try {
      const { page = 1, per_page = 20 } = req.query;
      const limit = parseInt(per_page);
      const offset = (parseInt(page) - 1) * limit;
      
      const activities = await Activity.findByUserId(req.user.id, limit, offset);
      res.json(activities);
    } catch (error) {
      res.status(500).json({ error: { message: error.message } });
    }
  },

  async getCities(req, res) {
    try {
      const cities = await Activity.getUniqueCities(req.user.id);
      res.json(cities);
    } catch (error) {
      res.status(500).json({ error: { message: error.message } });
    }
  },

  async syncActivities(req, res) {
    try {
      const perPage = 200; // Strava's max per page
      const maxPages = 10; // Fetch up to 2000 activities (200 * 10)
      
      let allSavedActivities = [];
      let geocodedCount = 0;
      
      // Fetch activities in batches
      for (let page = 1; page <= maxPages; page++) {
        const activities = await stravaService.getActivities(req.user.access_token, page, perPage);
        
        if (activities.length === 0) break; // No more activities
        
        for (const activity of activities) {
          // Check if activity already exists in database
          const existing = await Activity.findByStravaId(activity.id);
          
          // Get location from GPS coordinates only if not already in database
          let location = { city: null, state: null, country: null };
          if (!existing?.location_city && activity.start_latlng && activity.start_latlng.length === 2) {
            const [lat, lng] = activity.start_latlng;
            location = await getLocationFromCoords(lat, lng);
            geocodedCount++;
            // Reduced delay to 500ms for faster syncing
            await new Promise(resolve => setTimeout(resolve, 500));
          } else if (existing) {
            // Use existing location data
            location = {
              city: existing.location_city,
              state: existing.location_state,
              country: existing.location_country
            };
          }
          
          const activityData = {
            user_id: req.user.id,
            strava_activity_id: activity.id,
            name: activity.name,
            type: activity.type,
            distance: activity.distance,
            moving_time: activity.moving_time,
            elapsed_time: activity.elapsed_time,
            total_elevation_gain: activity.total_elevation_gain,
            start_date: activity.start_date,
            start_latlng: activity.start_latlng,
            end_latlng: activity.end_latlng,
            summary_polyline: activity.map?.summary_polyline,
            average_speed: activity.average_speed,
            max_speed: activity.max_speed,
            average_heartrate: activity.average_heartrate,
            max_heartrate: activity.max_heartrate,
            kudos_count: activity.kudos_count,
            location_city: location.city,
            location_state: location.state,
            location_country: location.country,
          };
          
          const saved = await Activity.create(activityData);
          allSavedActivities.push(saved);
        }
        
        if (activities.length < perPage) break; // Last page
      }

      res.json({
        message: 'Activities synced successfully',
        count: allSavedActivities.length,
        geocoded: geocodedCount,
        activities: allSavedActivities
      });
    } catch (error) {
      res.status(500).json({ error: { message: error.message } });
    }
  }
};
