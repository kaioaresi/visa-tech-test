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
DROP TABLE IF EXISTS shipment_events;
DROP TABLE IF EXISTS delivery_sla;
DROP TABLE IF EXISTS shipments;

CREATE TABLE shipments (
  shipment_id INT PRIMARY KEY,
  customer_id INT,
  status TEXT,
  origin TEXT,
  destination TEXT,
  created_at DATE,
  planned_delivery_date DATE,
  actual_delivery_date DATE,
  shipment_value NUMERIC(12, 2)
);

INSERT INTO shipments VALUES
(1, 101, 'IN_TRANSIT', 'BR', 'US', DATE '2026-06-01', DATE '2026-06-08', NULL, 12500.00),
(2, 102, 'DELIVERED', 'BR', 'CA', DATE '2026-06-02', DATE '2026-06-09', DATE '2026-06-08', 8400.00),
(3, 103, 'DELAYED', 'BR', 'MX', DATE '2026-06-03', DATE '2026-06-10', NULL, 15200.00),
(4, 104, 'DELIVERED', 'US', 'BR', DATE '2026-06-04', DATE '2026-06-11', DATE '2026-06-13', 9900.00),
(5, 105, 'CANCELLED', 'CA', 'US', DATE '2026-06-05', DATE '2026-06-12', NULL, 2300.00),
(6, 106, 'DELIVERED', 'BR', 'CL', DATE '2026-06-06', DATE '2026-06-13', DATE '2026-06-12', 17500.00),
(7, 107, 'IN_TRANSIT', 'AR', 'BR', DATE '2026-06-07', DATE '2026-06-14', NULL, 6200.00),
(8, 108, 'DELAYED', 'BR', 'US', DATE '2026-06-08', DATE '2026-06-15', NULL, 21200.00),
(9, 109, 'DELIVERED', 'US', 'CA', DATE '2026-06-09', DATE '2026-06-16', DATE '2026-06-16', 4100.00),
(10, 110, 'DELIVERED', 'MX', 'US', DATE '2026-06-10', DATE '2026-06-17', DATE '2026-06-18', 11800.00),
(11, 101, 'IN_TRANSIT', 'BR', 'CA', DATE '2026-06-11', DATE '2026-06-18', NULL, 7300.00),
(12, 102, 'DELIVERED', 'BR', 'US', DATE '2026-06-12', DATE '2026-06-19', DATE '2026-06-19', 16400.00),
(13, 103, 'DELAYED', 'BR', 'AR', DATE '2026-06-13', DATE '2026-06-20', NULL, 5300.00),
(14, 104, 'DELIVERED', 'CL', 'BR', DATE '2026-06-14', DATE '2026-06-21', DATE '2026-06-20', 14100.00),
(15, 105, 'CANCELLED', 'US', 'MX', DATE '2026-06-15', DATE '2026-06-22', NULL, 1900.00),
(16, 106, 'DELIVERED', 'BR', 'US', DATE '2026-06-16', DATE '2026-06-23', DATE '2026-06-25', 24700.00),
(17, 107, 'IN_TRANSIT', 'CA', 'BR', DATE '2026-06-17', DATE '2026-06-24', NULL, 8700.00),
(18, 108, 'DELIVERED', 'BR', 'CA', DATE '2026-06-18', DATE '2026-06-25', DATE '2026-06-24', 10200.00),
(19, 109, 'DELAYED', 'US', 'BR', DATE '2026-06-19', DATE '2026-06-26', NULL, 6900.00),
(20, 110, 'DELIVERED', 'BR', 'MX', DATE '2026-06-20', DATE '2026-06-27', DATE '2026-06-27', 13100.00);

CREATE TABLE shipment_events (
  event_id INT PRIMARY KEY,
  shipment_id INT REFERENCES shipments(shipment_id),
  event_type TEXT,
  event_location TEXT,
  event_time TIMESTAMP
);

INSERT INTO shipment_events VALUES
(1, 1, 'CREATED', 'BR', TIMESTAMP '2026-06-01 09:00:00'),
(2, 1, 'PICKED_UP', 'BR', TIMESTAMP '2026-06-02 10:30:00'),
(3, 2, 'CREATED', 'BR', TIMESTAMP '2026-06-02 08:45:00'),
(4, 2, 'DELIVERED', 'CA', TIMESTAMP '2026-06-08 16:10:00'),
(5, 3, 'CREATED', 'BR', TIMESTAMP '2026-06-03 11:20:00'),
(6, 3, 'CUSTOMS_HOLD', 'MX', TIMESTAMP '2026-06-09 14:00:00'),
(7, 4, 'CREATED', 'US', TIMESTAMP '2026-06-04 09:30:00'),
(8, 4, 'DELIVERED', 'BR', TIMESTAMP '2026-06-13 12:00:00'),
(9, 6, 'CREATED', 'BR', TIMESTAMP '2026-06-06 07:15:00'),
(10, 6, 'DELIVERED', 'CL', TIMESTAMP '2026-06-12 18:40:00'),
(11, 8, 'CREATED', 'BR', TIMESTAMP '2026-06-08 09:10:00'),
(12, 8, 'CUSTOMS_HOLD', 'US', TIMESTAMP '2026-06-15 10:00:00'),
(13, 12, 'CREATED', 'BR', TIMESTAMP '2026-06-12 08:00:00'),
(14, 12, 'DELIVERED', 'US', TIMESTAMP '2026-06-19 15:30:00'),
(15, 16, 'CREATED', 'BR', TIMESTAMP '2026-06-16 10:05:00'),
(16, 16, 'DELIVERED', 'US', TIMESTAMP '2026-06-25 17:25:00');

CREATE TABLE delivery_sla (
  lane_origin TEXT,
  lane_destination TEXT,
  target_days INT,
  priority TEXT,
  PRIMARY KEY (lane_origin, lane_destination)
);

INSERT INTO delivery_sla VALUES
('BR', 'US', 7, 'HIGH'),
('BR', 'CA', 7, 'MEDIUM'),
('BR', 'MX', 7, 'HIGH'),
('BR', 'CL', 7, 'MEDIUM'),
('BR', 'AR', 7, 'MEDIUM'),
('US', 'BR', 7, 'HIGH'),
('US', 'CA', 7, 'LOW'),
('US', 'MX', 7, 'LOW'),
('CA', 'US', 7, 'LOW'),
('CA', 'BR', 7, 'MEDIUM'),
('AR', 'BR', 7, 'MEDIUM'),
('CL', 'BR', 7, 'MEDIUM'),
('MX', 'US', 7, 'LOW');

SELECT * FROM shipments;
SQL

echo "PostgreSQL initialized successfully."
