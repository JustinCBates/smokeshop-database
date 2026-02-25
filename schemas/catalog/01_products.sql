-- ============================================================================
-- CATALOG SCHEMA: Products Table
-- ============================================================================
-- Product catalog for storefront display
-- Domain: Public-facing product information
-- ============================================================================

SET search_path TO catalog, public;

-- Products table
CREATE TABLE IF NOT EXISTS catalog.products (
  id SERIAL PRIMARY KEY,
  sku TEXT UNIQUE NOT NULL,
  product_name TEXT NOT NULL,
  product_description TEXT,
  category TEXT NOT NULL,
  price_in_cents INTEGER NOT NULL CHECK (price_in_cents >= 0),
  image_url TEXT,
  in_stock BOOLEAN DEFAULT true,
  featured BOOLEAN DEFAULT false,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Indexes for common queries
CREATE INDEX IF NOT EXISTS idx_products_category ON catalog.products(category);
CREATE INDEX IF NOT EXISTS idx_products_featured ON catalog.products(featured) WHERE featured = true;
CREATE INDEX IF NOT EXISTS idx_products_in_stock ON catalog.products(in_stock) WHERE in_stock = true;
CREATE INDEX IF NOT EXISTS idx_products_sku ON catalog.products(sku);

-- Full-text search index
CREATE INDEX IF NOT EXISTS idx_products_search ON catalog.products 
  USING gin(to_tsvector('english', product_name || ' ' || COALESCE(product_description, '')));

-- Trigger to update updated_at timestamp
CREATE OR REPLACE FUNCTION catalog.update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
   NEW.updated_at = NOW();
   RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER update_products_updated_at 
  BEFORE UPDATE ON catalog.products
  FOR EACH ROW 
  EXECUTE FUNCTION catalog.update_updated_at_column();

-- Row Level Security
ALTER TABLE catalog.products ENABLE ROW LEVEL SECURITY;

-- Allow public read access
CREATE POLICY "Public read access to products"
  ON catalog.products FOR SELECT
  TO public
  USING (true);

-- Comments for documentation
COMMENT ON TABLE catalog.products IS 'Product catalog for customer-facing storefront';
COMMENT ON COLUMN catalog.products.sku IS 'Unique stock keeping unit identifier';
COMMENT ON COLUMN catalog.products.price_in_cents IS 'Price stored in cents to avoid floating point issues';
COMMENT ON COLUMN catalog.products.featured IS 'Products displayed on homepage';

-- Success message
DO $$
BEGIN
  RAISE NOTICE '✅ Catalog products table created successfully';
END $$;
