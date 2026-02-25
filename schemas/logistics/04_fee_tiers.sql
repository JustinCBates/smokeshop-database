-- ============================================================================
-- LOGISTICS SCHEMA: Delivery Fee Tiers Table
-- ============================================================================
-- Delivery pricing by zone
-- ============================================================================

SET search_path TO logistics, public;

-- Delivery fee tiers table
CREATE TABLE IF NOT EXISTS logistics.delivery_fee_tiers (
  id SERIAL PRIMARY KEY,
  delivery_zone_id INTEGER NOT NULL REFERENCES logistics.delivery_zones(id) ON DELETE CASCADE,
  min_order_cents INTEGER NOT NULL CHECK (min_order_cents >= 0),
  max_order_cents INTEGER CHECK (max_order_cents IS NULL OR max_order_cents > min_order_cents),
  fee_cents INTEGER NOT NULL CHECK (fee_cents >= 0),
  is_active BOOLEAN DEFAULT true,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Indexes
CREATE INDEX IF NOT EXISTS idx_fee_tiers_zone ON logistics.delivery_fee_tiers(delivery_zone_id);

-- Comments
COMMENT ON TABLE logistics.delivery_fee_tiers IS 'Delivery fees by zone and order value';
COMMENT ON COLUMN logistics.delivery_fee_tiers.max_order_cents IS 'NULL means no upper limit';

-- Helper function: Calculate delivery fee
CREATE OR REPLACE FUNCTION logistics.calculate_delivery_fee(
  zone_id INTEGER,
  order_total_cents INTEGER
)
RETURNS INTEGER AS $$
DECLARE
  fee INTEGER;
BEGIN
  SELECT fee_cents INTO fee
  FROM logistics.delivery_fee_tiers
  WHERE delivery_zone_id = zone_id
    AND is_active = true
    AND min_order_cents <= order_total_cents
    AND (max_order_cents IS NULL OR max_order_cents >= order_total_cents)
  ORDER BY min_order_cents DESC
  LIMIT 1;
  
  RETURN COALESCE(fee, 0);
END;
$$ LANGUAGE plpgsql;

COMMENT ON FUNCTION logistics.calculate_delivery_fee IS 'Calculate delivery fee for zone and order total';

-- Success message
DO $$
BEGIN
  RAISE NOTICE '✅ Logistics delivery_fee_tiers table created successfully';
END $$;
