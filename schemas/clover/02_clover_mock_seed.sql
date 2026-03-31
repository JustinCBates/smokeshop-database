-- Clover mock seed data for local development

INSERT INTO clover.merchants (
  clover_merchant_id,
  merchant_name,
  country,
  currency,
  timezone
)
VALUES (
  'mock-merchant-001',
  'Uphoria Mock Merchant',
  'US',
  'USD',
  'America/Denver'
)
ON CONFLICT (clover_merchant_id)
DO UPDATE SET
  merchant_name = EXCLUDED.merchant_name,
  country = EXCLUDED.country,
  currency = EXCLUDED.currency,
  timezone = EXCLUDED.timezone,
  updated_at = now();

WITH merchant AS (
  SELECT id FROM clover.merchants WHERE clover_merchant_id = 'mock-merchant-001'
)
INSERT INTO clover.categories (merchant_id, clover_category_id, name, sort_order)
SELECT merchant.id, v.clover_category_id, v.name, v.sort_order
FROM merchant
CROSS JOIN (
  VALUES
    ('cat-vapes', 'Vapes', 10),
    ('cat-glass', 'Glass', 20),
    ('cat-accessories', 'Accessories', 30),
    ('cat-cbd', 'CBD', 40)
) AS v(clover_category_id, name, sort_order)
ON CONFLICT (merchant_id, clover_category_id)
DO UPDATE SET
  name = EXCLUDED.name,
  sort_order = EXCLUDED.sort_order,
  updated_at = now();

WITH merchant AS (
  SELECT id FROM clover.merchants WHERE clover_merchant_id = 'mock-merchant-001'
)
INSERT INTO clover.items (
  merchant_id,
  clover_item_id,
  code,
  name,
  description,
  price,
  hidden,
  stock_count,
  quantity
)
SELECT
  merchant.id,
  v.clover_item_id,
  v.code,
  v.name,
  v.description,
  v.price,
  v.hidden,
  v.stock_count,
  v.quantity
FROM merchant
CROSS JOIN (
  VALUES
    ('item-vape-1', 'VAPE-STARTER-001', 'Starter Vape Kit', 'Beginner friendly vape starter kit', 3999, false, 18, 18),
    ('item-vape-2', 'VAPE-PRO-002', 'Pro Vape Pen', 'Variable voltage rechargeable pen', 5499, false, 12, 12),
    ('item-glass-1', 'GLASS-BONG-001', 'Mini Glass Bong', 'Compact borosilicate water pipe', 6999, false, 7, 7),
    ('item-acc-1', 'ACC-GRINDER-001', 'Aluminum Grinder', '4-piece grinder with kief catcher', 2499, false, 26, 26),
    ('item-cbd-1', 'CBD-GUMMIES-001', 'CBD Gummies', '25mg broad spectrum gummies', 2999, false, 34, 34),
    ('item-acc-2', 'ROLL-PAPER-001', 'Rolling Papers', 'King size slim papers', 699, false, 50, 50)
) AS v(clover_item_id, code, name, description, price, hidden, stock_count, quantity)
ON CONFLICT (merchant_id, clover_item_id)
DO UPDATE SET
  code = EXCLUDED.code,
  name = EXCLUDED.name,
  description = EXCLUDED.description,
  price = EXCLUDED.price,
  hidden = EXCLUDED.hidden,
  stock_count = EXCLUDED.stock_count,
  quantity = EXCLUDED.quantity,
  updated_at = now();

WITH merchant AS (
  SELECT id FROM clover.merchants WHERE clover_merchant_id = 'mock-merchant-001'
),
item_category_pairs AS (
  SELECT * FROM (
    VALUES
      ('item-vape-1', 'cat-vapes'),
      ('item-vape-2', 'cat-vapes'),
      ('item-glass-1', 'cat-glass'),
      ('item-acc-1', 'cat-accessories'),
      ('item-cbd-1', 'cat-cbd'),
      ('item-acc-2', 'cat-accessories')
  ) AS v(item_id, category_id)
)
INSERT INTO clover.item_categories (item_id, category_id)
SELECT i.id, c.id
FROM item_category_pairs p
JOIN merchant m ON TRUE
JOIN clover.items i ON i.merchant_id = m.id AND i.clover_item_id = p.item_id
JOIN clover.categories c ON c.merchant_id = m.id AND c.clover_category_id = p.category_id
ON CONFLICT (item_id, category_id)
DO NOTHING;
