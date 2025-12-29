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
