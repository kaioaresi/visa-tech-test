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

CREATE TABLE customers (
  customer_id INT PRIMARY KEY,
  customer_name VARCHAR(100),
  country VARCHAR(50)
);

INSERT INTO customers VALUES
(101, 'ACME Logistics', 'US'),
(102, 'North Supply', 'CA');

SELECT * FROM customers;
SQL

echo "MySQL initialized successfully."
