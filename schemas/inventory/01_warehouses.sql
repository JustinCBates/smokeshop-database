-- ============================================================================
-- INVENTORY SCHEMA: Warehouses Table
-- ============================================================================
-- Physical warehouse/storage locations
-- ============================================================================

SET search_path TO inventory, public;

-- Warehouses table
CREATE TABLE IF NOT EXISTS inventory.warehouses (
  id SERIAL PRIMARY KEY,
  name TEXT NOT NULL,
  code TEXT UNIQUE NOT NULL,
  address TEXT,
  city TEXT,
  state TEXT,
  zip_code TEXT,
  capacity_units INTEGER,
  is_active BOOLEAN DEFAULT true,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Indexes
CREATE INDEX IF NOT EXISTS idx_warehouses_code ON inventory.warehouses(code);
CREATE INDEX IF NOT EXISTS idx_warehouses_active ON inventory.warehouses(is_active) WHERE is_active = true;

-- Comments
COMMENT ON TABLE inventory.warehouses IS 'Physical warehouse and storage locations';
COMMENT ON COLUMN inventory.warehouses.capacity_units IS 'Maximum storage capacity in units';

-- Success message
DO $$
BEGIN
  RAISE NOTICE '✅ Inventory warehouses table created successfully';
END $$;
