import { format } from 'date-fns';

export const formatDistance = (meters) => {
  const miles = meters / 1609.34; // Convert meters to miles
  return `${miles.toFixed(2)} mi`;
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
  const minutesPerMile = 1609.34 / (metersPerSecond * 60); // Minutes per mile
  const minutes = Math.floor(minutesPerMile);
  const seconds = Math.round((minutesPerMile - minutes) * 60);
  return `${minutes}:${seconds.toString().padStart(2, '0')}/mi`;
};

export const formatSpeed = (metersPerSecond) => {
  if (!metersPerSecond) return 'N/A';
  const milesPerHour = metersPerSecond * 2.23694; // Convert m/s to mph
  return `${milesPerHour.toFixed(1)} mph`;
};

export const formatDate = (dateString) => {
  return format(new Date(dateString), 'MMM dd, yyyy');
};

export const formatDateTime = (dateString) => {
  return format(new Date(dateString), 'MMM dd, yyyy HH:mm');
};

export const formatElevation = (meters) => {
  const feet = meters * 3.28084; // Convert meters to feet
  return `${Math.round(feet)} ft`;
};

// Made with Bob
