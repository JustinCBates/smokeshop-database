# Architecture Documentation

## Design Philosophy

This database is designed to demonstrate **pragmatic architecture** - showing understanding of microservices patterns while avoiding premature optimization.

---

## Domain Separation via Schemas

### Why Schemas Instead of Separate Databases?

**Current Approach: PostgreSQL Schemas**
```sql
-- All in one database, organized by domain
smokeshop
├── catalog (products, categories)
├── inventory (stock, warehouses)
├── orders (orders, payments)
└── logistics (delivery zones - PostGIS)
```

**Advantages:**
✅ **Simple deployment** - Single container, one connection string  
✅ **ACID transactions** - Can join across domains when needed  
✅ **Easier development** - One database to manage locally  
✅ **Foreign keys work** - Can enforce referential integrity  
✅ **Lower operational complexity** - One backup, one restore

**Future Migration Path:**
When scale demands it, each schema can become its own database/service with minimal refactoring since they're already logically separated.

---

## Domain Boundaries

### Catalog Domain
**Responsibility:** Product information for customer-facing features

**Why Separate:**
- Changes frequently (new products, pricing updates)
- Public read access (RLS policies)
- Could serve multiple storefronts
- Search/filtering performance critical

**Tables:**
- Products (SKU, name, description, pricing, images)
- Categories (taxonomy/hierarchy)

**Access Pattern:** Read-heavy, public

---

### Inventory Domain
**Responsibility:** Stock tracking and warehouse management

**Why Separate:**
- Different update cadence than catalog
- Internal-only access (not public)
- Could integrate with external WMS systems
- Stock movements create high transaction volume

**Tables:**
- Warehouses (locations, capacity)
- Stock levels (quantity by SKU + location)
- Stock movements (audit trail of changes)

**Access Pattern:** Write-heavy, restricted

---

### Orders Domain
**Responsibility:** Order processing and payment tracking

**Why Separate:**
- Highest transaction volume
- Strict data retention requirements
- PCI compliance considerations (payments)
- Different backup/recovery needs

**Tables:**
- Orders (customer, delivery info, status)
- Order items (line items, pricing snapshot)
- Payments (transaction tracking)

**Access Pattern:** Transactional, user-scoped (RLS)

---

### Logistics Domain (PostGIS)
**Responsibility:** Geographic delivery zones and routing

**Why Separate:**
- Requires PostGIS (heavy extension)
- Different query patterns (spatial)
- Relatively static data (zones don't change often)
- Could serve multiple services (delivery, in-store pickup, field service)

**Tables:**
- Regions (service areas with geography)
- Delivery zones (polygons with fee tiers)
- Pickup locations (point geometries)
- Delivery slots (time windows by zone)
- Fee tiers (pricing structure)

**Access Pattern:** Read-heavy, geo-spatial queries

**PostGIS Features Used:**
```sql
-- Point-in-polygon (is address in delivery zone?)
ST_Contains(zone.boundary, ST_SetSRID(ST_MakePoint(lng, lat), 4326))

-- Distance calculation (nearest pickup location)
ST_Distance(location.point, customer.point)

-- Within radius (find zones within 5km)
ST_DWithin(zone.boundary, point, 5000)
```

---

## Data Flow Example

### Placing an Order

```
1. Customer browses products
   → Query: catalog.products (read)

2. Check stock availability
   → Query: inventory.stock_levels (read)

3. Enter delivery address
   → Query: logistics.delivery_zones (ST_Contains - is address deliverable?)
   → Result: Zone ID, delivery fee

4. Select delivery slot
   → Query: logistics.delivery_slots (available times for zone)

5. Create order
   → Begin Transaction
   → Insert: orders.orders
   → Insert: orders.order_items (snapshot pricing from catalog)
   → Update: inventory.stock_levels (decrement)
   → Insert: inventory.stock_movements (audit)
   → Commit Transaction

6. Process payment
   → Insert: orders.payments
```

---

## Why Not Microservices Now?

**Could we split into 4 separate databases?** Yes.

**Should we?** Not yet. Here's why:

### Current Scale
- **Expected volume:** <100 orders/day initially
- **Product catalog:** <5,000 SKUs
- **Single geographic region:** Colorado only

All of this fits comfortably in one PostgreSQL instance.

### Complexity Cost
Separate databases would require:
- API layer for cross-domain queries
- Event system for data synchronization
- Distributed transaction handling
- 4x the operational overhead

### When to Split

**Catalog → Separate Service When:**
- Serving multiple brands/storefronts
- Need independent scaling for catalog reads
- Product data exceeds 100K SKUs

**Inventory → Separate Service When:**
- Integrating with external WMS
- Multi-warehouse with geographically distributed stock
- Stock movements exceed 10K/day

**Orders → Separate Service When:**
- Order volume exceeds 1,000/day
- Need dedicated database for PCI compliance
- Implementing order streaming/event sourcing

**Logistics → Separate Service When:**
- Multiple cities/states with different zone configs
- Need real-time route optimization
- Serving multiple delivery services

---

## Technology Choices

### PostgreSQL 15
**Why PostgreSQL:**
- ✅ Proven at scale (Instagram, Uber, Discord)
- ✅ JSON support for flexible schemas
- ✅ Strong ACID guarantees
- ✅ Excellent PostGIS integration
- ✅ Free and open source

**Alternatives Considered:**
- MySQL - Weaker geographic support
- MongoDB - No transactions across collections
- Supabase - Third-party hosting dependency

### PostGIS
**Why PostGIS:**
- ✅ Industry standard for geospatial
- ✅ Comprehensive spatial functions
- ✅ Excellent performance with GiST indexes
- ✅ Integration with mapping services

**Use Cases:**
- Geographic service area validation
- Distance calculations
- Route optimization
- Proximity searches

---

## Performance Considerations

### Indexing Strategy

**Primary Keys:** Auto-indexed (performance + integrity)

**Foreign Keys:** Manually indexed for JOIN performance
```sql
CREATE INDEX idx_order_items_order_id ON orders.order_items(order_id);
CREATE INDEX idx_stock_levels_sku ON inventory.stock_levels(sku);
```

**Geographic Data:** GiST indexes for spatial queries
```sql
CREATE INDEX idx_zones_boundary ON logistics.delivery_zones USING GIST(boundary);
CREATE INDEX idx_locations_point ON logistics.pickup_locations USING GIST(point);
```

**Composite Indexes:** For common query patterns
```sql
CREATE INDEX idx_products_category_price ON catalog.products(category, price_in_cents);
```

### Query Optimization

**Example: Find products in stock for delivery zone**
```sql
EXPLAIN ANALYZE
SELECT p.*
FROM catalog.products p
JOIN inventory.stock_levels sl ON p.sku = sl.sku
JOIN logistics.delivery_zones dz ON sl.warehouse_id = dz.default_warehouse_id
WHERE sl.quantity > 0
  AND ST_Contains(dz.boundary, ST_SetSRID(ST_MakePoint(-104.9903, 39.7392), 4326));
```

**Optimization techniques:**
- Index on `stock_levels.sku` and `stock_levels.warehouse_id`
- GiST index on `delivery_zones.boundary`
- Denormalize default_warehouse_id to avoid extra JOIN

---

## Security Model

### Row Level Security (RLS)

**Public Catalog:**
```sql
-- Anyone can read products
CREATE POLICY "Public read access" ON catalog.products
  FOR SELECT USING (true);
```

**User-Scoped Orders:**
```sql
-- Users can only see their own orders
CREATE POLICY "Users see own orders" ON orders.orders
  FOR SELECT USING (auth.uid() = user_id);
```

**Internal-Only Inventory:**
```sql
-- No public access, app uses service role
ALTER TABLE inventory.stock_levels ENABLE ROW LEVEL SECURITY;
-- No SELECT policy = app must use service role
```

### Authentication Integration

Designed to work with Supabase Auth or any JWT-based auth:
- `auth.uid()` function for current user
- Service role bypasses RLS for backend operations
- Application enforces business logic layer

---

## Backup & Recovery

### Recommended Strategy

**Daily automated backups:**
```bash
# Full backup
pg_dump -U smokeshop -Fc smokeshop > backup_$(date +%Y%m%d).dump

# Restore
pg_restore -U smokeshop -d smokeshop backup_20260225.dump
```

**Point-in-time recovery (production):**
- Enable WAL archiving
- Ship WAL files to S3/remote storage
- Can recover to any point in time

**Schema-specific backups:**
```bash
# Backup just catalog (for testing)
pg_dump -U smokeshop -n catalog smokeshop > catalog_backup.sql
```

---

## Monitoring

### Key Metrics

**Connection pooling:**
```sql
SELECT count(*) FROM pg_stat_activity WHERE datname = 'smokeshop';
```

**Slow queries:**
```sql
SELECT query, mean_exec_time, calls
FROM pg_stat_statements
ORDER BY mean_exec_time DESC
LIMIT 10;
```

**Table sizes:**
```sql
SELECT schemaname, tablename, pg_size_pretty(pg_total_relation_size(schemaname||'.'||tablename))
FROM pg_tables
WHERE schemaname IN ('catalog', 'inventory', 'orders', 'logistics')
ORDER BY pg_total_relation_size(schemaname||'.'||tablename) DESC;
```

---

## Future Enhancements

### Phase 2 (When Needed)
- Connection pooling (PgBouncer)
- Read replicas for analytics
- Partitioning for orders table (by month)
- TimescaleDB for time-series analytics

### Phase 3 (Scale)
- Extract catalog to separate service
- Event sourcing for inventory movements
- CDC (Change Data Capture) for cache invalidation
- Multi-region replication

---

## Design Principles Applied

1. **Start Simple, Scale Deliberately**  
   One database now, microservices when justified by data

2. **Separate Concerns, Enable Change**  
   Schema boundaries allow future extraction

3. **Choose Boring Technology**  
   PostgreSQL is proven, well-documented, widely supported

4. **Optimize for Read Patterns**  
   Indexes on common queries, denormalization where needed

5. **Security by Default**  
   RLS enabled, minimal privileges, no public writes

---

**Last Updated:** February 2026  
**Author:** Justin Bates  
**License:** MIT
