-- ============================================================================
-- ORDERS SCHEMA: Payments Table
-- ============================================================================
-- Payment transaction tracking
-- ============================================================================

SET search_path TO orders, public;

-- Payments table
CREATE TABLE IF NOT EXISTS orders.payments (
  id SERIAL PRIMARY KEY,
  order_id INTEGER NOT NULL REFERENCES orders.orders(id) ON DELETE CASCADE,
  payment_method TEXT NOT NULL CHECK (payment_method IN ('credit_card', 'crypto', 'cash')),
  payment_provider TEXT,
  transaction_id TEXT,
  amount_cents INTEGER NOT NULL CHECK (amount_cents >= 0),
  status TEXT NOT NULL DEFAULT 'pending' CHECK (status IN ('pending', 'completed', 'failed', 'refunded')),
  metadata JSONB,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  completed_at TIMESTAMP WITH TIME ZONE
);

-- Indexes
CREATE INDEX IF NOT EXISTS idx_payments_order_id ON orders.payments(order_id);
CREATE INDEX IF NOT EXISTS idx_payments_transaction_id ON orders.payments(transaction_id);
CREATE INDEX IF NOT EXISTS idx_payments_status ON orders.payments(status);

-- Row Level Security
ALTER TABLE orders.payments ENABLE ROW LEVEL SECURITY;

-- Users can view payments for their own orders
CREATE POLICY "Users can view own payments"
  ON orders.payments FOR SELECT
  USING (
    EXISTS (
      SELECT 1 FROM orders.orders o
      WHERE o.id = payments.order_id
      AND (auth.uid() = o.user_id OR o.user_id IS NULL)
    )
  );

-- Comments
COMMENT ON TABLE orders.payments IS 'Payment transaction records';
COMMENT ON COLUMN orders.payments.metadata IS 'JSON field for payment provider specific data';

-- Success message
DO $$
BEGIN
  RAISE NOTICE '✅ Orders payments table created successfully';
END $$;
