-- ============================================================================
-- ORDERS SCHEMA: Orders Table
-- ==================================================================

==========
-- Customer orders and fulfillment tracking
-- ============================================================================

SET search_path TO orders, public;

-- Orders table
CREATE TABLE IF NOT EXISTS orders.orders (
  id SERIAL PRIMARY KEY,
  order_number TEXT UNIQUE NOT NULL,
  user_id UUID,
  customer_email TEXT NOT NULL,
  customer_name TEXT,
  customer_phone TEXT,
  
  -- Delivery information
  delivery_type TEXT NOT NULL CHECK (delivery_type IN ('delivery', 'pickup')),
  delivery_address TEXT,
  delivery_city TEXT,
  delivery_state TEXT,
  delivery_zip TEXT,
  delivery_instructions TEXT,
  
  -- Fulfillment
  warehouse_id INTEGER,
  pickup_location_id INTEGER,
  delivery_slot_id INTEGER,
  
  -- Pricing
  subtotal_cents INTEGER NOT NULL CHECK (subtotal_cents >= 0),
  tax_cents INTEGER NOT NULL DEFAULT 0 CHECK (tax_cents >= 0),
  delivery_fee_cents INTEGER NOT NULL DEFAULT 0 CHECK (delivery_fee_cents >= 0),
  total_cents INTEGER NOT NULL CHECK (total_cents >= 0),
  
  -- Status tracking
  status TEXT NOT NULL DEFAULT 'pending' CHECK (status IN ('pending', 'confirmed', 'processing', 'ready', 'out_for_delivery', 'delivered', 'cancelled')),
  payment_status TEXT NOT NULL DEFAULT 'pending' CHECK (payment_status IN ('pending', 'paid', 'failed', 'refunded')),
  
  -- Timestamps
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  confirmed_at TIMESTAMP WITH TIME ZONE,
  delivered_at TIMESTAMP WITH TIME ZONE,
  cancelled_at TIMESTAMP WITH TIME ZONE
);

-- Indexes
CREATE INDEX IF NOT EXISTS idx_orders_user_id ON orders.orders(user_id);
CREATE INDEX IF NOT EXISTS idx_orders_order_number ON orders.orders(order_number);
CREATE INDEX IF NOT EXISTS idx_orders_status ON orders.orders(status);
CREATE INDEX IF NOT EXISTS idx_orders_created_at ON orders.orders(created_at DESC);
CREATE INDEX IF NOT EXISTS idx_orders_email ON orders.orders(customer_email);

-- Row Level Security
ALTER TABLE orders.orders ENABLE ROW LEVEL SECURITY;

-- Users can only see their own orders
CREATE POLICY "Users can view own orders"
  ON orders.orders FOR SELECT
  USING (auth.uid() = user_id OR user_id IS NULL);

-- Comments
COMMENT ON TABLE orders.orders IS 'Customer orders with delivery and fulfillment tracking';
COMMENT ON COLUMN orders.orders.order_number IS 'Human-readable order identifier';
COMMENT ON COLUMN orders.orders.total_cents IS 'Final order total: subtotal + tax + delivery_fee';

-- Success message
DO $$
BEGIN
  RAISE NOTICE '✅ Orders orders table created successfully';
END $$;
