-- ============================================================================
-- ORDERS SCHEMA: Seed Data
-- ============================================================================
-- Sample order for demonstration
-- ============================================================================

SET search_path TO orders, public;

-- Insert sample order
INSERT INTO orders.orders (
  order_number,
  customer_email,
  customer_name,
  customer_phone,
  delivery_type,
  delivery_address,
  delivery_city,
  delivery_state,
  delivery_zip,
  warehouse_id,
  subtotal_cents,
  tax_cents,
  delivery_fee_cents,
  total_cents,
  status,
  payment_status,
  created_at,
  confirmed_at
) VALUES (
  'ORD-001',
  'demo@example.com',
  'Demo Customer',
  '555-1234',
  'delivery',
  '1234 Main St',
  'Denver',
  'CO',
  '80202',
  1,
  7500,  -- $75.00 subtotal
  600,   -- $6.00 tax (8%)
  500,   -- $5.00 delivery
  8600,  -- $86.00 total
  'delivered',
  'paid',
  NOW() - INTERVAL '7 days',
  NOW() - INTERVAL '7 days'
) ON CONFLICT (order_number) DO NOTHING;

-- Insert order items for sample order
INSERT INTO orders.order_items (order_id, sku, product_name, product_description, quantity, unit_price_cents, total_price_cents)
SELECT 
  (SELECT id FROM orders.orders WHERE order_number = 'ORD-001'),
  'FLW001',
  'Blue Dream',
  'Classic sativa-dominant hybrid with sweet berry aroma',
  2,
  3500,
  7000
WHERE EXISTS (SELECT 1 FROM orders.orders WHERE order_number = 'ORD-001')
ON CONFLICT DO NOTHING;

INSERT INTO orders.order_items (order_id, sku, product_name, product_description, quantity, unit_price_cents, total_price_cents)
SELECT 
  (SELECT id FROM orders.orders WHERE order_number = 'ORD-001'),
  'EDB001',
  'Gummy Bears 100mg',
  'Assorted fruit flavored gummies',
  1,
  2500,
  2500
WHERE EXISTS (SELECT 1 FROM orders.orders WHERE order_number = 'ORD-001')
ON CONFLICT DO NOTHING;

-- Insert payment record
INSERT INTO orders.payments (order_id, payment_method, payment_provider, transaction_id, amount_cents, status, completed_at)
SELECT 
  (SELECT id FROM orders.orders WHERE order_number = 'ORD-001'),
  'crypto',
  'coinbase_commerce',
  'DEMO-TXN-12345',
  8600,
  'completed',
  NOW() - INTERVAL '7 days'
WHERE EXISTS (SELECT 1 FROM orders.orders WHERE order_number = 'ORD-001')
ON CONFLICT DO NOTHING;

-- Verify seeding
DO $$
DECLARE
  order_count INTEGER;
  item_count INTEGER;
BEGIN
  SELECT COUNT(*) INTO order_count FROM orders.orders;
  SELECT COUNT(*) INTO item_count FROM orders.order_items;
  
  RAISE NOTICE '✅ Seeded % orders with % items', order_count, item_count;
END $$;
