-- ============================================================================
-- INVENTORY SCHEMA: Stock Levels Table
-- ============================================================================
-- Current inventory levels by SKU and warehouse
-- ============================================================================

SET search_path TO inventory, public;

-- Stock levels table
CREATE TABLE IF NOT EXISTS inventory.stock_levels (
  id SERIAL PRIMARY KEY,
  sku TEXT NOT NULL,
  warehouse_id INTEGER NOT NULL REFERENCES inventory.warehouses(id) ON DELETE CASCADE,
  quantity INTEGER NOT NULL DEFAULT 0 CHECK (quantity >= 0),
  reserved_quantity INTEGER NOT NULL DEFAULT 0 CHECK (reserved_quantity >= 0),
  available_quantity INTEGER GENERATED ALWAYS AS (quantity - reserved_quantity) STORED,
  reorder_point INTEGER DEFAULT 10,
  last_counted_at TIMESTAMP WITH TIME ZONE,
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  UNIQUE(sku, warehouse_id)
);

-- Indexes
CREATE INDEX IF NOT EXISTS idx_stock_levels_sku ON inventory.stock_levels(sku);
CREATE INDEX IF NOT EXISTS idx_stock_levels_warehouse ON inventory.stock_levels(warehouse_id);
CREATE INDEX IF NOT EXISTS idx_stock_levels_available ON inventory.stock_levels(available_quantity) WHERE available_quantity > 0;

-- Trigger to update timestamp
CREATE OR REPLACE FUNCTION inventory.update_stock_levels_timestamp()
RETURNS TRIGGER AS $$
BEGIN
   NEW.updated_at = NOW();
   RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER update_stock_levels_updated_at 
  BEFORE UPDATE ON inventory.stock_levels
  FOR EACH ROW 
  EXECUTE FUNCTION inventory.update_stock_levels_timestamp();

-- Comments
COMMENT ON TABLE inventory.stock_levels IS 'Current inventory levels by SKU and location';
COMMENT ON COLUMN inventory.stock_levels.reserved_quantity IS 'Quantity allocated to orders but not yet shipped';
COMMENT ON COLUMN inventory.stock_levels.available_quantity IS 'Computed: quantity - reserved';

-- Success message
DO $$
BEGIN
  RAISE NOTICE '✅ Inventory stock_levels table created successfully';
END $$;
