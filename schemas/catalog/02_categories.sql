-- ============================================================================
-- CATALOG SCHEMA: Categories Table
-- ============================================================================
-- Product taxonomy and categorization
-- ============================================================================

SET search_path TO catalog, public;

-- Categories table
CREATE TABLE IF NOT EXISTS catalog.categories (
  id SERIAL PRIMARY KEY,
  slug TEXT UNIQUE NOT NULL,
  name TEXT NOT NULL,
  description TEXT,
  parent_id INTEGER REFERENCES catalog.categories(id) ON DELETE CASCADE,
  sort_order INTEGER DEFAULT 0,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Indexes
CREATE INDEX IF NOT EXISTS idx_categories_slug ON catalog.categories(slug);
CREATE INDEX IF NOT EXISTS idx_categories_parent ON catalog.categories(parent_id);

-- Row Level Security
ALTER TABLE catalog.categories ENABLE ROW LEVEL SECURITY;

-- Public read access
CREATE POLICY "Public read access to categories"
  ON catalog.categories FOR SELECT
  TO public
  USING (true);

-- Comments
COMMENT ON TABLE catalog.categories IS 'Product categories and taxonomy';
COMMENT ON COLUMN catalog.categories.parent_id IS 'Self-referential for hierarchical categories';

-- Success message
DO $$
BEGIN
  RAISE NOTICE '✅ Catalog categories table created successfully';
END $$;
