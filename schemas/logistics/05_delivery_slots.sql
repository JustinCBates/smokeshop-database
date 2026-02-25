-- ============================================================================
-- LOGISTICS SCHEMA: Delivery Slots Table
-- ============================================================================
-- Available delivery time windows by zone
-- ============================================================================

SET search_path TO logistics, public;

-- Delivery slots table
CREATE TABLE IF NOT EXISTS logistics.delivery_slots (
  id SERIAL PRIMARY KEY,
  delivery_zone_id INTEGER NOT NULL REFERENCES logistics.delivery_zones(id) ON DELETE CASCADE,
  slot_date DATE NOT NULL,
  start_time TIME NOT NULL,
  end_time TIME NOT NULL CHECK (end_time > start_time),
  max_orders INTEGER DEFAULT 10,
  current_orders INTEGER DEFAULT 0 CHECK (current_orders >= 0),
  is_available BOOLEAN GENERATED ALWAYS AS (current_orders < max_orders) STORED,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Indexes
CREATE INDEX IF NOT EXISTS idx_delivery_slots_zone ON logistics.delivery_slots(delivery_zone_id);
CREATE INDEX IF NOT EXISTS idx_delivery_slots_date ON logistics.delivery_slots(slot_date);
CREATE INDEX IF NOT EXISTS idx_delivery_slots_available ON logistics.delivery_slots(delivery_zone_id, slot_date) 
  WHERE is_available = true;

-- Unique constraint
CREATE UNIQUE INDEX idx_delivery_slots_unique 
  ON logistics.delivery_slots(delivery_zone_id, slot_date, start_time);

-- Comments
COMMENT ON TABLE logistics.delivery_slots IS 'Available delivery time windows with capacity management';
COMMENT ON COLUMN logistics.delivery_slots.is_available IS 'Computed: current_orders < max_orders';

-- Helper function: Get available delivery slots
CREATE OR REPLACE FUNCTION logistics.get_available_slots(
  zone_id INTEGER,
  from_date DATE DEFAULT CURRENT_DATE,
  days_ahead INTEGER DEFAULT 7
)
RETURNS TABLE(
  slot_id INTEGER,
  slot_date DATE,
  start_time TIME,
  end_time TIME,
  available_capacity INTEGER
) AS $$
BEGIN
  RETURN QUERY
  SELECT 
    ds.id,
    ds.slot_date,
    ds.start_time,
    ds.end_time,
    (ds.max_orders - ds.current_orders) as capacity
  FROM logistics.delivery_slots ds
  WHERE ds.delivery_zone_id = zone_id
    AND ds.slot_date BETWEEN from_date AND (from_date + days_ahead)
    AND ds.is_available = true
  ORDER BY ds.slot_date, ds.start_time;
END;
$$ LANGUAGE plpgsql;

COMMENT ON FUNCTION logistics.get_available_slots IS 'Get available delivery slots for zone and date range';

-- Success message
DO $$
BEGIN
  RAISE NOTICE '✅ Logistics delivery_slots table created successfully';
END $$;
