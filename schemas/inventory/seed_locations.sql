-- ============================================================================
-- INVENTORY SCHEMA: Seed Data
-- ============================================================================
-- Sample warehouses and initial stock levels
-- ============================================================================

SET search_path TO inventory, public;

-- Insert warehouses
INSERT INTO inventory.warehouses (name, code, address, city, state, zip_code, capacity_units, is_active) VALUES
  ('Denver Distribution Center', 'DDC', '1234 Industrial Way', 'Denver', 'CO', '80202', 10000, true),
  ('Colorado Springs Warehouse', 'CSW', '5678 Commerce Dr', 'Colorado Springs', 'CO', '80909', 5000, true),
  ('Boulder Fulfillment', 'BFL', '910 Pearl Street', 'Boulder', 'CO', '80302', 3000, true)
ON CONFLICT (code) DO NOTHING;

-- Stock all products at Denver Distribution Center with healthy quantities
INSERT INTO inventory.stock_levels (sku, warehouse_id, quantity, reserved_quantity, reorder_point, last_counted_at)
SELECT sku, 1, 100, 0, 10, NOW()
FROM catalog.products
ON CONFLICT (sku, warehouse_id) DO NOTHING;

-- Stock popular items at other warehouses
INSERT INTO inventory.stock_levels (sku, warehouse_id, quantity, reserved_quantity, reorder_point, last_counted_at) VALUES
  ('FLW001', 2, 50, 0, 10, NOW()),
  ('FLW002', 2, 50, 0, 10, NOW()),
  ('EDB001', 2, 75, 0, 15, NOW()),
  ('EDB002', 2, 75, 0, 15, NOW()),
  ('FLW001', 3, 25, 0, 5, NOW()),
  ('FLW002', 3, 25, 0, 5, NOW())
ON CONFLICT (sku, warehouse_id) DO NOTHING;

-- Create initial stock movements for audit trail
INSERT INTO inventory.stock_movements (sku, warehouse_id, movement_type, quantity, reference_type, notes, created_by)
SELECT 
  sl.sku,
  sl.warehouse_id,
  'receipt',
  sl.quantity,
  'initial',
  'Initial inventory setup',
  'system'
FROM inventory.stock_levels sl;

-- Verify seeding
DO $$
DECLARE
  warehouse_count INTEGER;
  stock_count INTEGER;
  total_units INTEGER;
BEGIN
  SELECT COUNT(*) INTO warehouse_count FROM inventory.warehouses;
  SELECT COUNT(*) INTO stock_count FROM inventory.stock_levels;
  SELECT SUM(quantity) INTO total_units FROM inventory.stock_levels;
  
  RAISE NOTICE '✅ Seeded % warehouses with % stock records (% total units)', warehouse_count, stock_count, total_units;
END $$;
