-- ============================================================================
-- LOGISTICS SCHEMA: Delivery Zones Table (PostGIS)
-- ============================================================================
-- Delivery zones within regions with polygon boundaries
-- ============================================================================

SET search_path TO logistics, public;

-- Delivery zones table
CREATE TABLE IF NOT EXISTS logistics.delivery_zones (
  id SERIAL PRIMARY KEY,
  region_id INTEGER NOT NULL REFERENCES logistics.regions(id) ON DELETE CASCADE,
  name TEXT NOT NULL,
  code TEXT UNIQUE NOT NULL,
  boundary GEOGRAPHY(POLYGON, 4326),
  default_warehouse_id INTEGER,
  is_active BOOLEAN DEFAULT true,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Spatial index
CREATE INDEX IF NOT EXISTS idx_delivery_zones_boundary ON logistics.delivery_zones USING GIST(boundary);
CREATE INDEX IF NOT EXISTS idx_delivery_zones_region ON logistics.delivery_zones(region_id);
CREATE INDEX IF NOT EXISTS idx_delivery_zones_code ON logistics.delivery_zones(code);

-- Comments
COMMENT ON TABLE logistics.delivery_zones IS 'Delivery zones with geographic polygons for fee calculation';
COMMENT ON COLUMN logistics.delivery_zones.default_warehouse_id IS 'Primary warehouse serving this zone';

-- Helper function: Find delivery zone for address
CREATE OR REPLACE FUNCTION logistics.find_delivery_zone(lat FLOAT, lng FLOAT)
RETURNS TABLE(
  zone_id INTEGER,
  zone_name TEXT,
  zone_code TEXT,
  region_id INTEGER,
  warehouse_id INTEGER
) AS $$
BEGIN
  RETURN QUERY
  SELECT 
    dz.id,
    dz.name,
    dz.code,
    dz.region_id,
    dz.default_warehouse_id
  FROM logistics.delivery_zones dz
  WHERE dz.is_active = true
    AND ST_Contains(
      dz.boundary::geometry,
      ST_SetSRID(ST_MakePoint(lng, lat), 4326)
    )
  LIMIT 1;
END;
$$ LANGUAGE plpgsql;

COMMENT ON FUNCTION logistics.find_delivery_zone IS 'Find delivery zone containing a lat/lng point';

-- Success message
DO $$
BEGIN
  RAISE NOTICE '✅ Logistics delivery_zones table created with PostGIS support';
END $$;
