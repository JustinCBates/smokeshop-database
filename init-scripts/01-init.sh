#!/bin/bash
set -e

# This script runs when the database is first initialized
# It creates schemas and runs the initial setup

psql -v ON_ERROR_STOP=1 --username "$POSTGRES_USER" --dbname "$POSTGRES_DB" <<-EOSQL
    -- Clover-only local mock baseline
    CREATE EXTENSION IF NOT EXISTS pgcrypto;
    CREATE SCHEMA IF NOT EXISTS clover;
    GRANT USAGE ON SCHEMA clover TO PUBLIC;
EOSQL

psql -v ON_ERROR_STOP=1 --username "$POSTGRES_USER" --dbname "$POSTGRES_DB" -f /schemas/clover/01_clover_mock_schema.sql
psql -v ON_ERROR_STOP=1 --username "$POSTGRES_USER" --dbname "$POSTGRES_DB" -f /schemas/clover/02_clover_mock_seed.sql

echo "✅ Database initialization complete!"
echo "🧪 Clover-only mock schema created"
echo "📊 Schema created: clover"
