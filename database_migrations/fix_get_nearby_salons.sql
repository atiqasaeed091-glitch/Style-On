-- Drop the existing function first because we are changing the return type
DROP FUNCTION IF EXISTS get_nearby_salons(numeric, numeric, integer);

-- Re-create the function without the city column (using latitude/longitude instead)
CREATE OR REPLACE FUNCTION get_nearby_salons(
  user_lat DECIMAL,
  user_lon DECIMAL,
  radius_km INTEGER DEFAULT 50
)
RETURNS TABLE (
  id UUID,
  name TEXT,
  address TEXT,
  salon_image_url TEXT,
  average_rating DECIMAL(3, 2),
  total_reviews INTEGER,
  offers_home_service BOOLEAN,
  tagline TEXT,
  description TEXT,
  latitude DECIMAL,
  longitude DECIMAL,
  distance_km DECIMAL
) AS $$
BEGIN
  RETURN QUERY
  SELECT 
    s.id,
    s.name,
    s.address,
    s.salon_image_url,
    s.average_rating,
    s.total_reviews,
    s.offers_home_service,
    s.tagline,
    s.description,
    s.latitude,
    s.longitude,
    calculate_distance(user_lat, user_lon, s.latitude, s.longitude) as distance
  FROM salons s
  WHERE 
    s.is_active = true
    AND s.latitude IS NOT NULL
    AND s.longitude IS NOT NULL
    AND calculate_distance(user_lat, user_lon, s.latitude, s.longitude) <= radius_km
  ORDER BY distance;
END;
$$ LANGUAGE plpgsql;
