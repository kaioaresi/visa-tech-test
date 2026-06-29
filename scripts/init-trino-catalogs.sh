#!/usr/bin/env sh
set -e

CATALOG_DIR="${CATALOG_DIR:-trino/catalog}"
SKIP_TRINO_RESTART="${SKIP_TRINO_RESTART:-false}"

echo "Creating Trino catalog directory..."

mkdir -p "${CATALOG_DIR}"

echo "Creating PostgreSQL catalog..."

cat > "${CATALOG_DIR}/postgres.properties" <<'CATALOG'
connector.name=postgresql
connection-url=jdbc:postgresql://postgres:5432/lab1visa
connection-user=trino
connection-password=visa@123
CATALOG

echo "Creating MySQL catalog..."

cat > "${CATALOG_DIR}/mysql.properties" <<'CATALOG'
connector.name=mysql
connection-url=jdbc:mysql://mysql_db:3306
connection-user=trino
connection-password=visa@123
CATALOG

if [ "${SKIP_TRINO_RESTART}" != "true" ]; then
  echo "Restarting Trino..."

  docker compose restart trino
fi

echo "Trino catalogs configured successfully."
