#!/usr/bin/env sh
set -e

MYSQL_HOST="${MYSQL_HOST:-localhost}"
MYSQL_PORT="${MYSQL_PORT:-3306}"
MYSQL_DATABASE="${MYSQL_DATABASE:-lab1visa}"
MYSQL_USER="${MYSQL_USER:-trino}"
MYSQL_PASSWORD="${MYSQL_PASSWORD:-visa@123}"

echo "Creating MySQL table and sample data..."

attempt=1
until mysql -h "${MYSQL_HOST}" -P "${MYSQL_PORT}" -u "${MYSQL_USER}" -p"${MYSQL_PASSWORD}" "${MYSQL_DATABASE}" -e "SELECT 1" >/dev/null 2>&1; do
  if [ "${attempt}" -ge 30 ]; then
    echo "Could not connect to MySQL after ${attempt} attempts." >&2
    exit 1
  fi

  attempt=$((attempt + 1))
  sleep 2
done

mysql -h "${MYSQL_HOST}" -P "${MYSQL_PORT}" -u "${MYSQL_USER}" -p"${MYSQL_PASSWORD}" "${MYSQL_DATABASE}" <<'SQL'
DROP TABLE IF EXISTS customers;
DROP TABLE IF EXISTS customer_segments;
DROP TABLE IF EXISTS regions;

CREATE TABLE customer_segments (
  segment_id INT PRIMARY KEY,
  segment_name VARCHAR(80),
  sla_tier VARCHAR(30)
);

INSERT INTO customer_segments VALUES
(1, 'Enterprise', 'Premium'),
(2, 'Mid Market', 'Standard'),
(3, 'Small Business', 'Basic');

CREATE TABLE regions (
  region_id INT PRIMARY KEY,
  country VARCHAR(50),
  region_name VARCHAR(80)
);

INSERT INTO regions VALUES
(1, 'US', 'North America'),
(2, 'CA', 'North America'),
(3, 'MX', 'North America'),
(4, 'BR', 'South America'),
(5, 'AR', 'South America'),
(6, 'CL', 'South America');

CREATE TABLE customers (
  customer_id INT PRIMARY KEY,
  customer_name VARCHAR(100),
  country VARCHAR(50),
  segment_id INT,
  region_id INT
);

INSERT INTO customers VALUES
(101, 'ACME Logistics', 'US', 1, 1),
(102, 'North Supply', 'CA', 2, 2),
(103, 'Azteca Freight', 'MX', 1, 3),
(104, 'Brasil Cargo', 'BR', 1, 4),
(105, 'Maple Retail', 'CA', 3, 2),
(106, 'Andes Supply', 'CL', 2, 6),
(107, 'Pampas Foods', 'AR', 2, 5),
(108, 'US Medical Parts', 'US', 1, 1),
(109, 'Northern Components', 'US', 3, 1),
(110, 'Monterrey Industrial', 'MX', 2, 3);

SELECT * FROM customers;
SQL

echo "MySQL initialized successfully."
