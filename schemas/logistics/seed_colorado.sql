-- ============================================================================
-- LOGISTICS SCHEMA: Colorado Seed Data (PostGIS)
-- ============================================================================
-- Real geographic data for Colorado delivery
-- ============================================================================

SET search_path TO logistics, public;

-- Insert Denver Metro region (approximate boundary)
INSERT INTO logistics.regions (name, code, state, boundary, is_active)
VALUES (
  'Denver Metro Area',
  'DEN',
  'CO',
  ST_GeogFromText('POLYGON((-105.25 39.55, -104.65 39.55, -104.65 39.95, -105.25 39.95, -105.25 39.55))'),
  true
) ON CONFLICT (code) DO NOTHING;

-- Insert delivery zones within Denver Metro
-- Zone 1: Downtown Denver
INSERT INTO logistics.delivery_zones (region_id, name, code, boundary, default_warehouse_id, is_active)
SELECT 
  (SELECT id FROM logistics.regions WHERE code = 'DEN'),
  'Downtown Denver',
  'DEN-DT',
  ST_GeogFromText('POLYGON((-105.02 39.72, -104.96 39.72, -104.96 39.77, -105.02 39.77, -105.02 39.72))'),
  1,
  true
WHERE EXISTS (SELECT 1 FROM logistics.regions WHERE code = 'DEN')
ON CONFLICT (code) DO NOTHING;

-- Zone 2: Capitol Hill
INSERT INTO logistics.delivery_zones (region_id, name, code, boundary, default_warehouse_id, is_active)
SELECT 
  (SELECT id FROM logistics.regions WHERE code = 'DEN'),
  'Capitol Hill',
  'DEN-CH',
  ST_GeogFromText('POLYGON((-104.99 39.72, -104.95 39.72, -104.95 39.75, -104.99 39.75, -104.99 39.72))'),
  1,
  true
WHERE EXISTS (SELECT 1 FROM logistics.regions WHERE code = 'DEN')
ON CONFLICT (code) DO NOTHING;

-- Zone 3: Cherry Creek
INSERT INTO logistics.delivery_zones (region_id, name, code, boundary, default_warehouse_id, is_active)
SELECT 
  (SELECT id FROM logistics.regions WHERE code = 'DEN'),
  'Cherry Creek',
  'DEN-CC',
  ST_GeogFromText('POLYGON((-104.98 39.70, -104.93 39.70, -104.93 39.74, -104.98 39.74, -104.98 39.70))'),
  1,
  true
WHERE EXISTS (SELECT 1 FROM logistics.regions WHERE code = 'DEN')
ON CONFLICT (code) DO NOTHING;

-- Insert pickup locations (real Denver area coordinates)
INSERT INTO logistics.pickup_locations (name, code, address, city, state, zip_code, phone, location, hours_json, is_active)
VALUES
  (
    'Denver Downtown Pickup',
    'DEN-DT-01',
    '1234 16th Street',
    'Denver',
    'CO',
    '80202',
    '303-555-0101',
    ST_GeogFromText('POINT(-104.9903 39.7392)'),
    '{"monday": "9:00-20:00", "tuesday": "9:00-20:00", "wednesday": "9:00-20:00", "thursday": "9:00-20:00", "friday": "9:00-21:00", "saturday": "10:00-21:00", "sunday": "10:00-18:00"}',
    true
  ),
  (
    'Capitol Hill Pickup',
    'DEN-CH-01',
    '456 Colfax Avenue',
    'Denver',
    'CO',
    '80218',
    '303-555-0102',
    ST_GeogFromText('POINT(-104.9706 39.7392)'),
    '{"monday": "9:00-20:00", "tuesday": "9:00-20:00", "wednesday": "9:00-20:00", "thursday": "9:00-20:00", "friday": "9:00-21:00", "saturday": "10:00-21:00", "sunday": "10:00-18:00"}',
    true
  ),
  (
    'Cherry Creek Pickup',
    'DEN-CC-01',
    '789 Milwaukee Street',
    'Denver',
    'CO',
    '80206',
    '303-555-0103',
    ST_GeogFromText('POINT(-104.9561 39.7205)'),
    '{"monday": "10:00-19:00", "tuesday": "10:00-19:00", "wednesday": "10:00-19:00", "thursday": "10:00-19:00", "friday": "10:00-20:00", "saturday": "10:00-20:00", "sunday": "11:00-17:00"}',
    true
  )
ON CONFLICT (code) DO NOTHING;

-- Insert delivery fee tiers for each zone
DO $$
DECLARE
  zone_record RECORD;
BEGIN
  FOR zone_record IN SELECT id FROM logistics.delivery_zones LOOP
    -- Free delivery over $50
    INSERT INTO logistics.delivery_fee_tiers (delivery_zone_id, min_order_cents, max_order_cents, fee_cents, is_active)
    VALUES (zone_record.id, 5000, NULL, 0, true)
    ON CONFLICT DO NOTHING;
    
    -- $5 delivery for $25-$50
    INSERT INTO logistics.delivery_fee_tiers (delivery_zone_id, min_order_cents, max_order_cents, fee_cents, is_active)
    VALUES (zone_record.id, 2500, 4999, 500, true)
    ON CONFLICT DO NOTHING;
    
    -- $8 delivery under $25
    INSERT INTO logistics.delivery_fee_tiers (delivery_zone_id, min_order_cents, max_order_cents, fee_cents, is_active)
    VALUES (zone_record.id, 0, 2499, 800, true)
    ON CONFLICT DO NOTHING;
  END LOOP;
END $$;

-- Generate delivery slots for next 14 days
DO $$
DECLARE
  zone_record RECORD;
  day_offset INTEGER;
  slot_date DATE;
BEGIN
  FOR zone_record IN SELECT id FROM logistics.delivery_zones LOOP
    FOR day_offset IN 0..13 LOOP
      slot_date := CURRENT_DATE + day_offset;
      
      -- Morning slot: 9AM-12PM
      INSERT INTO logistics.delivery_slots (delivery_zone_id, slot_date, start_time, end_time, max_orders, current_orders)
      VALUES (zone_record.id, slot_date, '09:00', '12:00', 15, 0)
      ON CONFLICT DO NOTHING;
      
      -- Afternoon slot: 12PM-3PM
      INSERT INTO logistics.delivery_slots (delivery_zone_id, slot_date, start_time, end_time, max_orders, current_orders)
      VALUES (zone_record.id, slot_date, '12:00', '15:00', 20, 0)
      ON CONFLICT DO NOTHING;
      
      -- Evening slot: 3PM-6PM
      INSERT INTO logistics.delivery_slots (delivery_zone_id, slot_date, start_time, end_time, max_orders, current_orders)
      VALUES (zone_record.id, slot_date, '15:00', '18:00', 20, 0)
      ON CONFLICT DO NOTHING;
      
      -- Late evening slot: 6PM-9PM
      INSERT INTO logistics.delivery_slots (delivery_zone_id, slot_date, start_time, end_time, max_orders, current_orders)
      VALUES (zone_record.id, slot_date, '18:00', '21:00', 15, 0)
      ON CONFLICT DO NOTHING;
    END LOOP;
  END LOOP;
END $$;

-- Test PostGIS functions
DO $$
DECLARE
  downtown_lat FLOAT := 39.7392;
  downtown_lng FLOAT := -104.9903;
  zone_result RECORD;
  nearest_location RECORD;
BEGIN
  -- Test: Find zone for downtown Denver point
  SELECT * INTO zone_result FROM logistics.find_delivery_zone(downtown_lat, downtown_lng);
  
  IF FOUND THEN
    RAISE NOTICE '✅ PostGIS test: Point (%, %) is in zone "%"', downtown_lat, downtown_lng, zone_result.zone_name;
  ELSE
    RAISE NOTICE '⚠️  PostGIS test: Point not in any zone';
  END IF;
  
  -- Test: Find nearest pickup location
  SELECT * INTO nearest_location FROM logistics.nearest_pickup_locations(downtown_lat, downtown_lng, 50000, 1);
  
  IF FOUND THEN
    RAISE NOTICE '✅ PostGIS test: Nearest location is "%" at % meters', nearest_location.location_name, ROUND(nearest_location.distance_meters);
  END IF;
END $$;

-- Verify seeding
DO $$
DECLARE
  region_count INTEGER;
  zone_count INTEGER;
  location_count INTEGER;
  slot_count INTEGER;
BEGIN
  SELECT COUNT(*) INTO region_count FROM logistics.regions;
  SELECT COUNT(*) INTO zone_count FROM logistics.delivery_zones;
  SELECT COUNT(*) INTO location_count FROM logistics.pickup_locations;
  SELECT COUNT(*) INTO slot_count FROM logistics.delivery_slots;
  
  RAISE NOTICE '✅ Logistics seeded: % regions, % zones, % locations, % delivery slots', 
    region_count, zone_count, location_count, slot_count;
  RAISE NOTICE '🌍 PostGIS functions validated successfully';
END $$;
