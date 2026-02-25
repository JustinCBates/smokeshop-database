-- ============================================================================
-- CATALOG SCHEMA: Seed Data
-- ============================================================================
-- Sample product data for demonstration
-- 24 products across 4 categories
-- ============================================================================

SET search_path TO catalog, public;

-- Insert categories
INSERT INTO catalog.categories (slug, name, description, sort_order) VALUES
  ('flower', 'Premium Botanicals', 'Curated botanical selections (21+ only)', 1),
  ('edibles', 'Edibles', 'Infused treats and confections', 2),
  ('concentrates', 'Concentrates', 'Premium extracts and concentrates', 3),
  ('pre-rolls', 'Pre-Rolls', 'Ready-to-enjoy convenience', 4)
ON CONFLICT (slug) DO NOTHING;

-- Insert products
INSERT INTO catalog.products (sku, product_name, product_description, category, price_in_cents, image_url, in_stock, featured) VALUES
  -- Flower (8 products) - first 4 featured
  ('FLW001', 'Blue Dream', 'Classic sativa-dominant hybrid with sweet berry aroma', 'flower', 3500, '/images/products/blue-dream.webp', true, true),
  ('FLW002', 'OG Kush', 'Legendary indica-dominant strain with earthy pine notes', 'flower', 4000, '/images/products/og-kush.webp', true, true),
  ('FLW003', 'Girl Scout Cookies', 'Popular hybrid with sweet and earthy flavors', 'flower', 4500, '/images/products/girl-scout-cookies.webp', true, true),
  ('FLW004', 'Sour Diesel', 'Energizing sativa with diesel aroma', 'flower', 3800, '/images/products/sour-diesel.webp', true, true),
  ('FLW005', 'Granddaddy Purple', 'Relaxing indica with grape and berry notes', 'flower', 4200, '/images/products/granddaddy-purple.webp', true, false),
  ('FLW006', 'Jack Herer', 'Uplifting sativa named after cannabis activist', 'flower', 4000, '/images/products/jack-herer.webp', true, false),
  ('FLW007', 'Wedding Cake', 'Potent hybrid with vanilla and earthy flavors', 'flower', 4800, '/images/products/wedding-cake.webp', true, false),
  ('FLW008', 'Northern Lights', 'Classic indica for relaxation', 'flower', 3600, '/images/products/northern-lights.webp', true, false),
  
  -- Edibles (8 products)
  ('EDB001', 'Gummy Bears 100mg', 'Assorted fruit flavored gummies, 10mg per piece', 'edibles', 2500, '/images/products/gummy-bears.webp', true, false),
  ('EDB002', 'Chocolate Bar 200mg', 'Premium dark chocolate infused with THC', 'edibles', 3000, '/images/products/chocolate-bar.webp', true, false),
  ('EDB003', 'Cookie Bites 150mg', 'Chocolate chip cookie bites, 15mg each', 'edibles', 2800, '/images/products/cookie-bites.webp', true, false),
  ('EDB004', 'Hard Candy 100mg', 'Long-lasting hard candies in mixed flavors', 'edibles', 2200, '/images/products/hard-candy.webp', true, false),
  ('EDB005', 'Brownie Squares 250mg', 'Fudgy brownies with rich chocolate flavor', 'edibles', 3500, '/images/products/brownie-squares.webp', true, false),
  ('EDB006', 'Mints 50mg', 'Discreet breath mints, 5mg each', 'edibles', 1800, '/images/products/mints.webp', true, false),
  ('EDB007', 'Caramels 100mg', 'Soft caramels with sea salt, 10mg each', 'edibles', 2600, '/images/products/caramels.webp', true, false),
  ('EDB008', 'Fruit Chews 150mg', 'Chewy taffy-style candies', 'edibles', 2400, '/images/products/fruit-chews.webp', true, false),
  
  -- Concentrates (4 products)
  ('CON001', 'Live Resin Cart - Hybrid', 'Premium live resin cartridge, 1g', 'concentrates', 5500, '/images/products/live-resin-cart.webp', true, false),
  ('CON002', 'Shatter - Sativa', 'High-quality shatter concentrate, 1g', 'concentrates', 4500, '/images/products/shatter.webp', true, false),
  ('CON003', 'Wax - Indica', 'Smooth wax concentrate, 1g', 'concentrates', 5000, '/images/products/wax.webp', true, false),
  ('CON004', 'Distillate Syringe', 'Pure THC distillate, 1g syringe', 'concentrates', 6000, '/images/products/distillate.webp', true, false),
  
  -- Pre-rolls (4 products)
  ('PRE001', 'Indica Pre-Roll 5pk', 'Five premium indica pre-rolls', 'pre-rolls', 3200, '/images/products/indica-preroll.webp', true, false),
  ('PRE002', 'Sativa Pre-Roll 5pk', 'Five energizing sativa pre-rolls', 'pre-rolls', 3200, '/images/products/sativa-preroll.webp', true, false),
  ('PRE003', 'Hybrid Pre-Roll 5pk', 'Five balanced hybrid pre-rolls', 'pre-rolls', 3200, '/images/products/hybrid-preroll.webp', true, false),
  ('PRE004', 'Infused Pre-Roll 3pk', 'Three diamond-infused premium pre-rolls', 'pre-rolls', 4500, '/images/products/infused-preroll.webp', true, false)
ON CONFLICT (sku) DO NOTHING;

-- Verify seeding
DO $$
DECLARE
  product_count INTEGER;
  featured_count INTEGER;
BEGIN
  SELECT COUNT(*) INTO product_count FROM catalog.products;
  SELECT COUNT(*) INTO featured_count FROM catalog.products WHERE featured = true;
  
  RAISE NOTICE '✅ Seeded % products (% featured)', product_count, featured_count;
END $$;
