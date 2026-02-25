# Database Migrations Guide

This guide explains how to set up and manage the Smokeshop database.

---

## Quick Start

### Full Fresh Setup

```bash
# Start database
docker-compose up -d

# Wait for database to be ready
docker-compose exec postgres pg_isready -U smokeshop

# Run all migrations in order
docker-compose exec postgres bash -c "
  cd /schemas &&
  psql -U smokeshop -d smokeshop -f catalog/01_products.sql &&
  psql -U smokeshop -d smokeshop -f catalog/02_categories.sql &&
  psql -U smokeshop -d smokeshop -f catalog/seed_products.sql &&
  psql -U smokeshop -d smokeshop -f inventory/01_warehouses.sql &&
  psql -U smokeshop -d smokeshop -f inventory/02_stock_levels.sql &&
  psql -U smokeshop -d smokeshop -f inventory/03_movements.sql &&
  psql -U smokeshop -d smokeshop -f inventory/seed_locations.sql &&
  psql -U smokeshop -d smokeshop -f orders/01_orders.sql &&
  psql -U smokeshop -d smokeshop -f orders/02_order_items.sql &&
  psql -U smokeshop -d smokeshop -f orders/03_payments.sql &&
  psql -U smokeshop -d smokeshop -f orders/seed_initial.sql &&
  psql -U smokeshop -d smokeshop -f logistics/01_regions.sql &&
  psql -U smokeshop -d smokeshop -f logistics/02_delivery_zones.sql &&
  psql -U smokeshop -d smokeshop -f logistics/03_pickup_locations.sql &&
  psql -U smokeshop -d smokeshop -f logistics/04_fee_tiers.sql &&
  psql -U smokeshop -d smokeshop -f logistics/05_delivery_slots.sql &&
  psql -U smokeshop -d smokeshop -f logistics/seed_colorado.sql
"

# Verify
docker-compose exec postgres psql -U smokeshop -d smokeshop -c "
  SELECT 'Products: ' || count(*) FROM catalog.products
  UNION ALL
  SELECT 'Warehouses: ' || count(*) FROM inventory.warehouses
  UNION ALL
  SELECT 'Orders: ' || count(*) FROM orders.orders
  UNION ALL
  SELECT 'Delivery Zones: ' || count(*) FROM logistics.delivery_zones;
"
```

---

## Migration Order

**IMPORTANT:** Run in this exact order due to dependencies.

### 1. Catalog Domain
```bash
psql -U smokeshop -d smokeshop -f schemas/catalog/01_products.sql
psql -U smokeshop -d smokeshop -f schemas/catalog/02_categories.sql
psql -U smokeshop -d smokeshop -f schemas/catalog/seed_products.sql
```

### 2. Inventory Domain
```bash
psql -U smokeshop -d smokeshop -f schemas/inventory/01_warehouses.sql
psql -U smokeshop -d smokeshop -f schemas/inventory/02_stock_levels.sql
psql -U smokeshop -d smokeshop -f schemas/inventory/03_movements.sql
psql -U smokeshop -d smokeshop -f schemas/inventory/seed_locations.sql
```

### 3. Orders Domain
```bash
psql -U smokeshop -d smokeshop -f schemas/orders/01_orders.sql
psql -U smokeshop -d smokeshop -f schemas/orders/02_order_items.sql
psql -U smokeshop -d smokeshop -f schemas/orders/03_payments.sql
psql -U smokeshop -d smokeshop -f schemas/orders/seed_initial.sql
```

### 4. Logistics Domain (PostGIS Required)
```bash
psql -U smokeshop -d smokeshop -f schemas/logistics/01_regions.sql
psql -U smokeshop -d smokeshop -f schemas/logistics/02_delivery_zones.sql
psql -U smokeshop -d smokeshop -f schemas/logistics/03_pickup_locations.sql
psql -U smokeshop -d smokeshop -f schemas/logistics/04_fee_tiers.sql
psql -U smokeshop -d smokeshop -f schemas/logistics/05_delivery_slots.sql
psql -U smokeshop -d smokeshop -f schemas/logistics/seed_colorado.sql
```

---

## Individual Domain Setup

### Catalog Only
```bash
for file in schemas/catalog/*.sql; do
  psql -U smokeshop -d smokeshop -f "$file"
done
```

### Inventory Only
```bash
for file in schemas/inventory/*.sql; do
  psql -U smokeshop -d smokeshop -f "$file"
done
```

### Orders Only
```bash
for file in schemas/orders/*.sql; do
  psql -U smokeshop -d smokeshop -f "$file"
done
```

### Logistics Only
```bash
for file in schemas/logistics/*.sql; do
  psql -U smokeshop -d smokeshop -f "$file"
done
```

---

## Reset / Clean Database

### Drop All Schemas
```sql
DROP SCHEMA IF EXISTS catalog CASCADE;
DROP SCHEMA IF EXISTS inventory CASCADE;
DROP SCHEMA IF EXISTS orders CASCADE;
DROP SCHEMA IF EXISTS logistics CASCADE;
```

### Recreate Schemas
```sql
CREATE SCHEMA catalog;
CREATE SCHEMA inventory;
CREATE SCHEMA orders;
CREATE SCHEMA logistics;
```

Then run migrations again.

---

## Verification Queries

### Check Table Counts
```sql
SELECT 
  schemaname,
  tablename,
  n_live_tup as row_count
FROM pg_stat_user_tables
WHERE schemaname IN ('catalog', 'inventory', 'orders', 'logistics')
ORDER BY schemaname, tablename;
```

### Check PostGIS
```sql
SELECT PostGIS_version();

-- Test geographic query
SELECT * FROM logistics.find_delivery_zone(39.7392, -104.9903);
```

### Check Indexes
```sql
SELECT 
  schemaname,
  tablename,
  indexname,
  indexdef
FROM pg_indexes
WHERE schemaname IN ('catalog', 'inventory', 'orders', 'logistics')
ORDER BY schemaname, tablename;
```

---

## Troubleshooting

### Connection Refused
```bash
# Check container status
docker-compose ps

# Check logs
docker-compose logs postgres

# Restart
docker-compose restart postgres
```

### Permission Errors
```bash
# Grant permissions
docker-compose exec postgres psql -U smokeshop -d smokeshop -c "
  GRANT ALL PRIVILEGES ON ALL TABLES IN SCHEMA catalog TO smokeshop;
  GRANT ALL PRIVILEGES ON ALL TABLES IN SCHEMA inventory TO smokeshop;
  GRANT ALL PRIVILEGES ON ALL TABLES IN SCHEMA orders TO smokeshop;
  GRANT ALL PRIVILEGES ON ALL TABLES IN SCHEMA logistics TO smokeshop;
"
```

### PostGIS Not Found
```bash
# Enable PostGIS
docker-compose exec postgres psql -U smokeshop -d smokeshop -c "
  CREATE EXTENSION IF NOT EXISTS postgis;
  SELECT PostGIS_version();
"
```

---

## Production Deployment

For production, use a migration tool like:
- [migrate](https://github.com/golang-migrate/migrate)
- [Flyway](https://flywaydb.org/)
- [Liquibase](https://www.liquibase.org/)

Example with golang-migrate:
```bash
migrate -path migrations/ -database "postgresql://smokeshop:password@host:5432/smokeshop" up
```

---

**Last Updated:** February 2026
