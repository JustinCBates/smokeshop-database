#!/bin/bash
set -e

# This script runs when the database is first initialized
# It creates schemas and runs the initial setup

psql -v ON_ERROR_STOP=1 --username "$POSTGRES_USER" --dbname "$POSTGRES_DB" <<-EOSQL
    -- Enable required extensions
    CREATE EXTENSION IF NOT EXISTS postgis;
    CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
    CREATE EXTENSION IF NOT EXISTS pg_trgm;

    -- Create schemas
    CREATE SCHEMA IF NOT EXISTS catalog;
    CREATE SCHEMA IF NOT EXISTS inventory;
    CREATE SCHEMA IF NOT EXISTS orders;
    CREATE SCHEMA IF NOT EXISTS logistics;

    -- Grant usage on schemas
    GRANT USAGE ON SCHEMA catalog TO PUBLIC;
    GRANT USAGE ON SCHEMA inventory TO PUBLIC;
    GRANT USAGE ON SCHEMA orders TO PUBLIC;
    GRANT USAGE ON SCHEMA logistics TO PUBLIC;

    -- Verify PostGIS
    SELECT 'PostGIS ' || PostGIS_version() || ' enabled successfully' AS status;
EOSQL

echo "✅ Database initialization complete!"
echo "📊 Schemas created: catalog, inventory, orders, logistics"
echo "🌍 PostGIS extension enabled"
echo ""
echo "Next steps:"
echo "1. Run schema creation scripts from /schemas"
echo "2. Seed initial data"
