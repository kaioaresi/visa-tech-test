#!/usr/bin/env sh
set -e

POSTGRES_HOST="${POSTGRES_HOST:-localhost}"
POSTGRES_PORT="${POSTGRES_PORT:-5432}"
POSTGRES_DB="${POSTGRES_DB:-lab1visa}"
POSTGRES_USER="${POSTGRES_USER:-trino}"
POSTGRES_PASSWORD="${POSTGRES_PASSWORD:-visa@123}"

echo "Creating PostgreSQL watch model data..."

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
DROP TABLE IF EXISTS shipment_events;
DROP TABLE IF EXISTS delivery_sla;
DROP TABLE IF EXISTS shipments;
DROP TABLE IF EXISTS watch_models;

CREATE TABLE watch_models (
  watch_id INT PRIMARY KEY,
  brand_name TEXT NOT NULL,
  model_name TEXT NOT NULL,
  horology_level TEXT NOT NULL,
  price_usd NUMERIC(12, 2) NOT NULL,
  origin_country TEXT NOT NULL
);

INSERT INTO watch_models VALUES
(1, 'Casio', 'F-91W', 'simple', 22.00, 'Japan'),
(2, 'Timex', 'Weekender 38', 'simple', 59.00, 'United States'),
(3, 'Seiko', '5 Sports SRPD55', 'simple', 295.00, 'Japan'),
(4, 'Orient', 'Bambino Version 4', 'simple', 230.00, 'Japan'),
(5, 'Citizen', 'Tsuyosa NJ0150', 'simple', 450.00, 'Japan'),
(6, 'Swatch', 'Clearly Gent', 'simple', 85.00, 'Switzerland'),
(7, 'Tissot', 'Gentleman Powermatic 80', 'mid', 875.00, 'Switzerland'),
(8, 'Hamilton', 'Khaki Field Mechanical', 'mid', 595.00, 'Switzerland'),
(9, 'Longines', 'Master Collection Moonphase', 'mid', 3350.00, 'Switzerland'),
(10, 'Oris', 'Big Crown Pointer Date', 'mid', 2100.00, 'Switzerland'),
(11, 'Sinn', '556 I', 'mid', 1560.00, 'Germany'),
(12, 'Nomos Glashutte', 'Tangente 38', 'mid', 2330.00, 'Germany'),
(13, 'Omega', 'Speedmaster Moonwatch Professional', 'haute_horlogerie', 8000.00, 'Switzerland'),
(14, 'Rolex', 'Submariner Date', 'haute_horlogerie', 10250.00, 'Switzerland'),
(15, 'Grand Seiko', 'Snowflake SBGA211', 'haute_horlogerie', 6200.00, 'Japan'),
(16, 'Jaeger-LeCoultre', 'Reverso Tribute Monoface', 'haute_horlogerie', 9450.00, 'Switzerland'),
(17, 'Patek Philippe', 'Calatrava 6119R', 'haute_horlogerie', 31610.00, 'Switzerland'),
(18, 'Audemars Piguet', 'Royal Oak Selfwinding', 'haute_horlogerie', 28500.00, 'Switzerland'),
(19, 'Vacheron Constantin', 'Overseas Self-Winding', 'haute_horlogerie', 25000.00, 'Switzerland');

SELECT * FROM watch_models;
SQL

echo "PostgreSQL initialized successfully."
