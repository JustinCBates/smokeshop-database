# Smokeshop Database

PostgreSQL database service for e-commerce cannabis delivery platform. Architected with domain separation for scalability while maintaining deployment simplicity.

## 🏗️ Architecture

**Technology Stack:**
- PostgreSQL 15
- PostGIS 3.3 (geospatial extensions)
- Docker & Docker Compose

**Domain Organization:**
- **Catalog** - Product information, categories, pricing
- **Inventory** - Stock levels, warehouse management
- **Orders** - Order processing, payment tracking
- **Logistics** - Delivery zones, regions, pickup locations (PostGIS)

See [ARCHITECTURE.md](ARCHITECTURE.md) for detailed design decisions.

---

## 🚀 Quick Start

### Prerequisites
- Docker & Docker Compose installed
- 2GB free RAM
- Port 5432 available

### Run locally

```bash
# Clone repository
git clone https://github.com/JustinCBates/smokeshop-database.git
cd smokeshop-database

# Configure environment
cp .env.example .env
# Edit .env with your settings

# Start database
docker-compose up -d

# Check status
docker-compose ps

# View logs
docker-compose logs -f postgres
```

Database will be available at `localhost:5432`

---

## 📊 Database Schemas

### Catalog Schema
Product catalog and categories for public-facing storefront.

**Tables:**
- `catalog.products` - Product information, SKU, pricing
- `catalog.categories` - Product categories/taxonomy

**Seed Data:** 24 sample products across 4 categories

### Inventory Schema  
Stock management and warehouse tracking.

**Tables:**
- `inventory.warehouses` - Warehouse/storage locations
- `inventory.stock_levels` - Current stock by location/SKU
- `inventory.stock_movements` - Movement history/audit trail

### Orders Schema
Order processing and fulfillment.

**Tables:**
- `orders.orders` - Order master records
- `orders.order_items` - Line items per order
- `orders.payments` - Payment tracking

### Logistics Schema (PostGIS)
Geographic delivery zones and pickup locations.

**Tables:**
- `logistics.regions` - Service regions with geographic boundaries
- `logistics.delivery_zones` - Delivery zones (polygons)
- `logistics.pickup_locations` - Physical pickup locations (points)
- `logistics.delivery_fee_tiers` - Pricing by zone
- `logistics.delivery_slots` - Available delivery time windows

**PostGIS Features:**
- Geographic queries (point-in-polygon)
- Distance calculations
- Route optimization support

---

## 🔧 Development

### Connecting to Database

```bash
# Using psql CLI
docker-compose exec postgres psql -U smokeshop -d smokeshop

# Or from your application
DATABASE_URL=postgresql://smokeshop:yourpassword@localhost:5432/smokeshop
```

### Running Migrations

```bash
# Run all schema creation scripts
docker-compose exec postgres psql -U smokeshop -d smokeshop -f /docker-entrypoint-initdb.d/01_init.sql

# Or manually
psql -U smokeshop -d smokeshop < schemas/catalog/01_products.sql
```

### Seeding Data

```bash
# Seed all domains
docker-compose exec postgres bash -c "
  psql -U smokeshop -d smokeshop -f /schemas/catalog/seed_products.sql
  psql -U smokeshop -d smokeshop -f /schemas/inventory/seed_locations.sql
  psql -U smokeshop -d smokeshop -f /schemas/logistics/seed_colorado.sql
"
```

### Backup & Restore

```bash
# Backup
docker-compose exec postgres pg_dump -U smokeshop smokeshop > backup.sql

# Restore
docker-compose exec -T postgres psql -U smokeshop smokeshop < backup.sql
```

---

## 🗂️ Project Structure

```
smokeshop-database/
├── README.md                    # This file
├── ARCHITECTURE.md              # Design decisions & rationale
├── docker-compose.yml           # Container orchestration
├── Dockerfile                   # PostgreSQL + PostGIS image
├── .env.example                 # Environment template
├── .gitignore                   
│
├── schemas/
│   ├── catalog/                 # Product catalog domain
│   │   ├── 01_products.sql
│   │   ├── 02_categories.sql
│   │   └── seed_products.sql
│   ├── inventory/               # Inventory management domain
│   │   ├── 01_warehouses.sql
│   │   ├── 02_stock_levels.sql
│   │   ├── 03_movements.sql
│   │   └── seed_locations.sql
│   ├── orders/                  # Order fulfillment domain
│   │   ├── 01_orders.sql
│   │   ├── 02_order_items.sql
│   │   ├── 03_payments.sql
│   │   └── seed_initial.sql
│   └── logistics/               # Delivery/logistics domain (PostGIS)
│       ├── 01_regions.sql
│       ├── 02_delivery_zones.sql
│       ├── 03_pickup_locations.sql
│       ├── 04_fee_tiers.sql
│       ├── 05_delivery_slots.sql
│       └── seed_colorado.sql
│
└── migrations/
    └── README.md                # Migration guide
```

---

## 🔐 Security

- **Row Level Security (RLS)** enabled on public-facing tables
- **Read-only policies** for catalog data
- **Authenticated writes** for orders/inventory
- **Environment variables** for sensitive credentials
- **No credentials** committed to repository

---

## 📈 Performance

- **Indexes** on all foreign keys and frequently queried columns
- **GiST indexes** on geographic columns (PostGIS)
- **EXPLAIN ANALYZE** examples in schema files
- **Connection pooling** recommended for production

---

## 🧪 Testing

```bash
# Run schema tests
docker-compose exec postgres psql -U smokeshop -d smokeshop -c "
  SELECT count(*) as product_count FROM catalog.products;
  SELECT count(*) as order_count FROM orders.orders;
  SELECT PostGIS_version();
"
```

---

## 🚢 Production Deployment

### Environment Variables

```bash
POSTGRES_USER=smokeshop
POSTGRES_PASSWORD=<strong-password>
POSTGRES_DB=smokeshop
POSTGRES_PORT=5432
PGDATA=/var/lib/postgresql/data/pgdata
```

### Recommended Settings

- **PgBouncer** for connection pooling
- **pg_stat_statements** for query monitoring
- **Automated backups** via cron or backup service
- **Replication** for high availability

---

## 📝 License

MIT License - See LICENSE file for details

---

## 🤝 Contributing

This is a portfolio/demonstration project. For questions or suggestions, open an issue.

---

## 📚 Resources

- [PostgreSQL Documentation](https://www.postgresql.org/docs/)
- [PostGIS Documentation](https://postgis.net/documentation/)
- [Docker Compose Reference](https://docs.docker.com/compose/)
