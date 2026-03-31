# Smokeshop Database

PostgreSQL database service for local Clover mock development. The current baseline is Clover-only schema data shapes for payments, orders, customers, items, categories, discounts, employees, and related entities.

## 🏗️ Architecture

**Technology Stack:**
- PostgreSQL 15
- PostGIS 3.3 (geospatial extensions)
- Docker & Docker Compose

**Domain Organization:**
- **Clover** - Clover API mock storage model for local development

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

### Clover Schema
Local mock schema for Clover module data.

**Schema:**
- `clover`

**Tables:**
- `clover.merchants`
- `clover.customers`
- `clover.customer_emails`
- `clover.customer_phones`
- `clover.customer_addresses`
- `clover.employees`
- `clover.categories`
- `clover.discounts`
- `clover.items`
- `clover.item_categories`
- `clover.stocks`
- `clover.orders`
- `clover.order_line_items`
- `clover.payments`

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
# Clover schema is created automatically on first container init.
# To apply manually:
docker-compose exec postgres psql -U smokeshop -d smokeshop -f /schemas/clover/01_clover_mock_schema.sql
```

### Pre-push CI Rig (Development Branch)

This repo includes a local pre-push quality gate for pushes targeting `development`.

Checks performed:
- Docker Compose config validation (`docker compose -f docker-compose.yml config -q`)
- Clover schema file presence/non-empty validation
- Required Clover DDL markers in `schemas/clover/01_clover_mock_schema.sql`

Enable hooks once per clone:

```bash
git config core.hooksPath .husky
```

Run manually:

```bash
sh scripts/ci-rig.sh
```

### Seeding Data

No seed data is applied by default in Clover-only mode.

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
│   └── clover/                  # Clover-only mock schema
│       └── 01_clover_mock_schema.sql
│
└── migrations/
    └── README.md                # Migration guide
```

---

## 🔐 Security

- **Environment variables** for sensitive credentials
- **No credentials** committed to repository

---

## 📈 Performance

- **Indexes** on key foreign keys and merchant-linked Clover entities
- **Connection pooling** recommended for production

---

## 🧪 Testing

```bash
# Run schema tests
docker-compose exec postgres psql -U smokeshop -d smokeshop -c "
  SELECT count(*) as merchants FROM clover.merchants;
  SELECT count(*) as payments FROM clover.payments;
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
