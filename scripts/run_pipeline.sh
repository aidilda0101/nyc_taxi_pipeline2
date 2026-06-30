#!/bin/bash
set -e

# ==========================
# Load environment variables
# ==========================
set -a
source .env
set +a

echo ""
echo "====================================="
echo "1. Downloading dataset"
echo "====================================="
python scripts/01_download.py

echo ""
echo "====================================="
echo "2. Loading raw data"
echo "====================================="
python scripts/02_load_raw.py

echo ""
echo "====================================="
echo "3. Building Data Warehouse"
echo "====================================="
PGPASSWORD="$PG_PASS" psql \
    -h "$PG_HOST" \
    -p "$PG_PORT" \
    -U "$PG_USER" \
    -d "$PG_DB" \
    -f sql/dw_build.sql

echo ""
echo "====================================="
echo "4. Copying marts to ClickHouse"
echo "====================================="
python scripts/04_pg_to_clickhouse.py

echo ""
echo "====================================="
echo "5. Running reconciliation"
echo "====================================="
python scripts/05_reconcile.py

echo ""
echo "====================================="
echo "PIPELINE COMPLETED SUCCESSFULLY ✓"
echo "====================================="
