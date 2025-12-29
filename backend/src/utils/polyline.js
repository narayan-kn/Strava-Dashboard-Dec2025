import polyline from '@mapbox/polyline';

export const decodePolyline = (encoded) => {
  if (!encoded) return null;
  return polyline.decode(encoded);
};

export const encodePolyline = (coordinates) => {
  if (!coordinates) return null;
  return polyline.encode(coordinates);
};
