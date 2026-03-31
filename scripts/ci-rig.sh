#!/usr/bin/env sh
set -e

echo "[ci:rig] Validating docker compose configuration..."
docker compose -f docker-compose.yml config -q

echo "[ci:rig] Validating Clover schema SQL presence..."
SCHEMA_FILE="schemas/clover/01_clover_mock_schema.sql"

if [ ! -s "$SCHEMA_FILE" ]; then
  echo "[ci:rig] Missing or empty $SCHEMA_FILE"
  exit 1
fi

echo "[ci:rig] Checking required Clover schema markers..."
grep -q "CREATE SCHEMA IF NOT EXISTS clover" "$SCHEMA_FILE"
grep -q "CREATE TABLE IF NOT EXISTS clover.merchants" "$SCHEMA_FILE"
grep -q "CREATE TABLE IF NOT EXISTS clover.items" "$SCHEMA_FILE"
grep -q "CREATE TABLE IF NOT EXISTS clover.orders" "$SCHEMA_FILE"

echo "[ci:rig] All database pre-push checks passed."
