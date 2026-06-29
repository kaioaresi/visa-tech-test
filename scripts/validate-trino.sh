#!/usr/bin/env sh
set -eu

TRINO_CONTAINER="${TRINO_CONTAINER:-trino}"
TRINO_SERVER="${TRINO_SERVER:-https://localhost:8443}"
TRINO_USER="${TRINO_USER:-metabase}"
TRINO_PASSWORD="${TRINO_PASSWORD:-metabase1}"
QUERY_DIR="${QUERY_DIR:-queries}"

if [ ! -d "${QUERY_DIR}" ]; then
  echo "Query directory not found: ${QUERY_DIR}" >&2
  exit 1
fi

for query_file in "${QUERY_DIR}"/*.sql; do
  echo
  echo "==> ${query_file}"
  query="$(cat "${query_file}")"

  docker exec -e "TRINO_PASSWORD=${TRINO_PASSWORD}" "${TRINO_CONTAINER}" trino \
    --server "${TRINO_SERVER}" \
    --insecure \
    --user "${TRINO_USER}" \
    --password \
    --execute "${query}"
done

echo
echo "Trino validation completed."
