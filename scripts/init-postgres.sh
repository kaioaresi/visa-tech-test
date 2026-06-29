#!/usr/bin/env sh
set -e

POSTGRES_HOST="${POSTGRES_HOST:-localhost}"
POSTGRES_PORT="${POSTGRES_PORT:-5432}"
POSTGRES_DB="${POSTGRES_DB:-lab1visa}"
POSTGRES_USER="${POSTGRES_USER:-trino}"
POSTGRES_PASSWORD="${POSTGRES_PASSWORD:-visa@123}"

echo "Creating PostgreSQL table and sample data..."

export PGPASSWORD="${POSTGRES_PASSWORD}"

attempt=1
until psql -h "${POSTGRES_HOST}" -p "${POSTGRES_PORT}" -U "${POSTGRES_USER}" -d "${POSTGRES_DB}" -c "SELECT 1" >/dev/null 2>&1; do
  if [ "${attempt}" -ge 30 ]; then
    echo "Could not connect to PostgreSQL after ${attempt} attempts." >&2
    exit 1
  fi

  attempt=$((attempt + 1))
  sleep 2
done

psql -h "${POSTGRES_HOST}" -p "${POSTGRES_PORT}" -U "${POSTGRES_USER}" -d "${POSTGRES_DB}" <<'SQL'
DROP TABLE IF EXISTS shipments;

CREATE TABLE shipments (
  shipment_id INT PRIMARY KEY,
  customer_id INT,
  status TEXT,
  origin TEXT,
  destination TEXT
);

INSERT INTO shipments VALUES
(1, 101, 'IN_TRANSIT', 'BR', 'US'),
(2, 102, 'DELIVERED', 'BR', 'CA');

SELECT * FROM shipments;
SQL

echo "PostgreSQL initialized successfully."
