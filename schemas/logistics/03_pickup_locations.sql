-- ============================================================================
-- LOGISTICS SCHEMA: Pickup Locations Table (PostGIS)
-- ============================================================================
-- Physical pickup locations with point geometry
-- ============================================================================

SET search_path TO logistics, public;

-- Pickup locations table
CREATE TABLE IF NOT EXISTS logistics.pickup_locations (
  id SERIAL PRIMARY KEY,
  name TEXT NOT NULL,
  code TEXT UNIQUE NOT NULL,
  address TEXT NOT NULL,
  city TEXT NOT NULL,
  state TEXT NOT NULL,
  zip_code TEXT NOT NULL,
  phone TEXT,
  location GEOGRAPHY(POINT, 4326),
  hours_json JSONB,
  is_active BOOLEAN DEFAULT true,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Spatial index for proximity searches
CREATE INDEX IF NOT EXISTS idx_pickup_locations_location ON logistics.pickup_locations USING GIST(location);
CREATE INDEX IF NOT EXISTS idx_pickup_locations_code ON logistics.pickup_locations(code);

-- Comments
COMMENT ON TABLE logistics.pickup_locations IS 'Physical pickup locations with geographic points';
COMMENT ON COLUMN logistics.pickup_locations.location IS 'Geographic point (SRID 4326 - WGS84)';
COMMENT ON COLUMN logistics.pickup_locations.hours_json IS 'Store hours by day of week';

-- Helper function: Find nearest pickup locations
CREATE OR REPLACE FUNCTION logistics.nearest_pickup_locations(
  lat FLOAT,
  lng FLOAT,
  max_distance_meters FLOAT DEFAULT 50000,
  limit_count INTEGER DEFAULT 5
)
RETURNS TABLE(
  location_id INTEGER,
  location_name TEXT,
  location_address TEXT,
  distance_meters FLOAT
) AS $$
BEGIN
  RETURN QUERY
  SELECT 
    pl.id,
    pl.name,
    pl.address,
    ST_Distance(
      pl.location::geometry,
      ST_SetSRID(ST_MakePoint(lng, lat), 4326)
    ) as distance
  FROM logistics.pickup_locations pl
  WHERE pl.is_active = true
    AND ST_DWithin(
      pl.location::geometry,
      ST_SetSRID(ST_MakePoint(lng, lat), 4326),
      max_distance_meters
    )
  ORDER BY distance
  LIMIT limit_count;
END;
$$ LANGUAGE plpgsql;

COMMENT ON FUNCTION logistics.nearest_pickup_locations IS 'Find nearest active pickup locations within distance';

-- Success message
DO $$
BEGIN
  RAISE NOTICE '✅ Logistics pickup_locations table created with PostGIS support';
END $$;
