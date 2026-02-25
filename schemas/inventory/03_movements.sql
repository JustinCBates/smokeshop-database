-- ============================================================================
-- INVENTORY SCHEMA: Stock Movements Table
-- ============================================================================
-- Audit trail of all inventory changes
-- ============================================================================

SET search_path TO inventory, public;

-- Stock movements table
CREATE TABLE IF NOT EXISTS inventory.stock_movements (
  id SERIAL PRIMARY KEY,
  sku TEXT NOT NULL,
  warehouse_id INTEGER NOT NULL REFERENCES inventory.warehouses(id) ON DELETE CASCADE,
  movement_type TEXT NOT NULL CHECK (movement_type IN ('receipt', 'sale', 'adjustment', 'transfer', 'return', 'damage')),
  quantity INTEGER NOT NULL,
  reference_id TEXT,
  reference_type TEXT,
  notes TEXT,
  created_by TEXT,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Indexes
CREATE INDEX IF NOT EXISTS idx_stock_movements_sku ON inventory.stock_movements(sku);
CREATE INDEX IF NOT EXISTS idx_stock_movements_warehouse ON inventory.stock_movements(warehouse_id);
CREATE INDEX IF NOT EXISTS idx_stock_movements_created_at ON inventory.stock_movements(created_at DESC);
CREATE INDEX IF NOT EXISTS idx_stock_movements_reference ON inventory.stock_movements(reference_type, reference_id);

-- Comments
COMMENT ON TABLE inventory.stock_movements IS 'Audit trail of all inventory transactions';
COMMENT ON COLUMN inventory.stock_movements.movement_type IS 'Type: receipt|sale|adjustment|transfer|return|damage';
COMMENT ON COLUMN inventory.stock_movements.quantity IS 'Positive for increase, negative for decrease';
COMMENT ON COLUMN inventory.stock_movements.reference_id IS 'Related order/transfer/receipt ID';

-- Success message
DO $$
BEGIN
  RAISE NOTICE '✅ Inventory stock_movements table created successfully';
END $$;
