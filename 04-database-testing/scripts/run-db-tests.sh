#!/usr/bin/env bash
set -euo pipefail

DB_HOST="${DB_HOST:-localhost}"
DB_PORT="${DB_PORT:-5432}"
DB_NAME="${DB_NAME:-hotel_qa}"
DB_USER="${DB_USER:-postgres}"

echo "=== 1. Creating schema ==="
psql -h "$DB_HOST" -p "$DB_PORT" -U "$DB_USER" -d "$DB_NAME" -v ON_ERROR_STOP=1 -f 04-database-testing/sql/01_schema.sql

echo "=== 2. Seeding baseline test data ==="
psql -h "$DB_HOST" -p "$DB_PORT" -U "$DB_USER" -d "$DB_NAME" -v ON_ERROR_STOP=1 -f 04-database-testing/test-data/02_seed_data.sql

echo "=== 3. Running QA validation queries ==="
psql -h "$DB_HOST" -p "$DB_PORT" -U "$DB_USER" -d "$DB_NAME" -v ON_ERROR_STOP=1 -f 04-database-testing/sql/03_qa_validation_queries.sql

echo "=== 4. Running negative & boundary constraint tests ==="
psql -h "$DB_HOST" -p "$DB_PORT" -U "$DB_USER" -d "$DB_NAME" -v ON_ERROR_STOP=1 -f 04-database-testing/sql/04_negative_constraint_tests.sql

echo "=== All PostgreSQL QA tests passed! ==="