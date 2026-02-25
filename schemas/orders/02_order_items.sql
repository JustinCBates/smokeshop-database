-- ============================================================================
-- ORDERS SCHEMA: Order Items Table
-- ============================================================================
-- Line items for each order (denormalized product data snapshot)
-- ============================================================================

SET search_path TO orders, public;

-- Order items table
CREATE TABLE IF NOT EXISTS orders.order_items (
  id SERIAL PRIMARY KEY,
  order_id INTEGER NOT NULL REFERENCES orders.orders(id) ON DELETE CASCADE,
  sku TEXT NOT NULL,
  product_name TEXT NOT NULL,
  product_description TEXT,
  quantity INTEGER NOT NULL CHECK (quantity > 0),
  unit_price_cents INTEGER NOT NULL CHECK (unit_price_cents >= 0),
  total_price_cents INTEGER NOT NULL CHECK (total_price_cents >= 0),
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Indexes
CREATE INDEX IF NOT EXISTS idx_order_items_order_id ON orders.order_items(order_id);
CREATE INDEX IF NOT EXISTS idx_order_items_sku ON orders.order_items(sku);

-- Row Level Security
ALTER TABLE orders.order_items ENABLE ROW LEVEL SECURITY;

-- Users can view items for their own orders
CREATE POLICY "Users can view own order items"
  ON orders.order_items FOR SELECT
  USING (
    EXISTS (
      SELECT 1 FROM orders.orders o
      WHERE o.id = order_items.order_id
      AND (auth.uid() = o.user_id OR o.user_id IS NULL)
    )
  );

-- Comments
COMMENT ON TABLE orders.order_items IS 'Line items with snapshot of product data at time of purchase';
COMMENT ON COLUMN orders.order_items.product_name IS 'Snapshot of product name (denormalized)';
COMMENT ON COLUMN orders.order_items.total_price_cents IS 'Computed: quantity × unit_price_cents';

-- Success message
DO $$
BEGIN
  RAISE NOTICE '✅ Orders order_items table created successfully';
END $$;
