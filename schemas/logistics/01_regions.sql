-- ============================================================================
-- LOGISTICS SCHEMA: Regions Table (PostGIS)
-- ============================================================================
-- Service regions with geographic boundaries
-- Requires PostGIS extension
-- ============================================================================

SET search_path TO logistics, public;

-- Verify PostGIS is available
DO $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_extension WHERE extname = 'postgis') THEN
    RAISE EXCEPTION 'PostGIS extension must be enabled first!';
  END IF;
END $$;

-- Regions table
CREATE TABLE IF NOT EXISTS logistics.regions (
  id SERIAL PRIMARY KEY,
  name TEXT NOT NULL,
  code TEXT UNIQUE NOT NULL,
  state TEXT NOT NULL,
  boundary GEOGRAPHY(POLYGON, 4326),
  is_active BOOLEAN DEFAULT true,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Spatial index (GiST)
CREATE INDEX IF NOT EXISTS idx_regions_boundary ON logistics.regions USING GIST(boundary);
CREATE INDEX IF NOT EXISTS idx_regions_code ON logistics.regions(code);

-- Comments
COMMENT ON TABLE logistics.regions IS 'Service regions with geographic boundaries (PostGIS)';
COMMENT ON COLUMN logistics.regions.boundary IS 'Geographic boundary polygon (SRID 4326 - WGS84)';

-- Helper function: Check if point is in region
CREATE OR REPLACE FUNCTION logistics.point_in_region(lat FLOAT, lng FLOAT)
RETURNS TABLE(region_id INTEGER, region_name TEXT, region_code TEXT) AS $$
BEGIN
  RETURN QUERY
  SELECT r.id, r.name, r.code
  FROM logistics.regions r
  WHERE r.is_active = true
    AND ST_Contains(
      r.boundary::geometry,
      ST_SetSRID(ST_MakePoint(lng, lat), 4326)
    );
END;
$$ LANGUAGE plpgsql;

COMMENT ON FUNCTION logistics.point_in_region IS 'Find which region contains a given lat/lng point';

-- Success message
DO $$
BEGIN
  RAISE NOTICE '✅ Logistics regions table created with PostGIS support';
END $$;
