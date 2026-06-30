#!/usr/bin/env sh
set -eu

METABASE_URL="${METABASE_URL:-http://localhost:3000}"
METABASE_SITE_NAME="${METABASE_SITE_NAME:-Visa Tech Test}"
METABASE_ADMIN_EMAIL="${METABASE_ADMIN_EMAIL:-admin@example.com}"
METABASE_ADMIN_PASSWORD="${METABASE_ADMIN_PASSWORD:-metabase1}"
METABASE_ADMIN_FIRST_NAME="${METABASE_ADMIN_FIRST_NAME:-Admin}"
METABASE_ADMIN_LAST_NAME="${METABASE_ADMIN_LAST_NAME:-User}"

METABASE_DATABASE_NAME="${METABASE_DATABASE_NAME:-Trino Federation}"
METABASE_ANIME_DATABASE_NAME="${METABASE_ANIME_DATABASE_NAME:-Trino Anime Catalog}"
METABASE_DATABASE_ENGINE="${METABASE_DATABASE_ENGINE:-starburst}"
TRINO_HOST="${TRINO_HOST:-trino}"
TRINO_PORT="${TRINO_PORT:-8443}"
TRINO_CATALOG="${TRINO_CATALOG:-postgres}"
TRINO_SCHEMA="${TRINO_SCHEMA:-public}"
TRINO_ANIME_CATALOG="${TRINO_ANIME_CATALOG:-mysql}"
TRINO_ANIME_SCHEMA="${TRINO_ANIME_SCHEMA:-lab1visa}"
TRINO_USER="${TRINO_USER:-metabase}"
TRINO_PASSWORD="${TRINO_PASSWORD:-metabase1}"
TRINO_SSL="${TRINO_SSL:-true}"
TRINO_ADDITIONAL_OPTIONS="${TRINO_ADDITIONAL_OPTIONS:-SSLVerification=NONE}"

json_escape() {
  printf '%s' "$1" | sed 's/\\/\\\\/g; s/"/\\"/g'
}

api_get() {
  curl -fsSL "${METABASE_URL}$1"
}

echo "Waiting for Metabase at ${METABASE_URL}"
attempt=1
until properties="$(api_get /api/session/properties 2>/dev/null)"; do
  if [ "${attempt}" -ge 60 ]; then
    echo "Could not reach Metabase after ${attempt} attempts." >&2
    exit 1
  fi

  attempt=$((attempt + 1))
  sleep 2
done

has_user_setup="$(printf '%s' "${properties}" | sed -n 's/.*"has-user-setup":\([^,}]*\).*/\1/p')"

if [ "${has_user_setup}" = "false" ]; then
  setup_token="$(printf '%s' "${properties}" | sed -n 's/.*"setup-token":"\([^"]*\)".*/\1/p')"

  if [ -z "${setup_token}" ]; then
    echo "Metabase setup token was not found." >&2
    exit 1
  fi

  echo "Running initial Metabase setup"
  setup_payload="$(cat <<EOF
{
  "token": "$(json_escape "${setup_token}")",
  "user": {
    "first_name": "$(json_escape "${METABASE_ADMIN_FIRST_NAME}")",
    "last_name": "$(json_escape "${METABASE_ADMIN_LAST_NAME}")",
    "email": "$(json_escape "${METABASE_ADMIN_EMAIL}")",
    "password": "$(json_escape "${METABASE_ADMIN_PASSWORD}")"
  },
  "prefs": {
    "site_name": "$(json_escape "${METABASE_SITE_NAME}")",
    "site_locale": "en",
    "allow_tracking": false
  },
  "database": null
}
EOF
)"

  curl -fsSL \
    -H "Content-Type: application/json" \
    -X POST \
    -d "${setup_payload}" \
    "${METABASE_URL}/api/setup" >/dev/null
else
  echo "Metabase setup already completed"
fi

echo "Authenticating Metabase admin"
session_payload="$(cat <<EOF
{
  "username": "$(json_escape "${METABASE_ADMIN_EMAIL}")",
  "password": "$(json_escape "${METABASE_ADMIN_PASSWORD}")"
}
EOF
)"

session_response="$(curl -fsSL \
  -H "Content-Type: application/json" \
  -X POST \
  -d "${session_payload}" \
  "${METABASE_URL}/api/session")"

session_id="$(printf '%s' "${session_response}" | sed -n 's/.*"id":"\([^"]*\)".*/\1/p')"

if [ -z "${session_id}" ]; then
  echo "Could not authenticate Metabase admin." >&2
  exit 1
fi

create_or_update_database() {
  database_name="$1"
  trino_catalog="$2"
  trino_schema="$3"

  database_payload="$(cat <<EOF
{
  "name": "$(json_escape "${database_name}")",
  "engine": "$(json_escape "${METABASE_DATABASE_ENGINE}")",
  "details": {
    "host": "$(json_escape "${TRINO_HOST}")",
    "port": ${TRINO_PORT},
    "catalog": "$(json_escape "${trino_catalog}")",
    "schema": "$(json_escape "${trino_schema}")",
    "user": "$(json_escape "${TRINO_USER}")",
    "password": "$(json_escape "${TRINO_PASSWORD}")",
    "ssl": ${TRINO_SSL},
    "additional-options": "$(json_escape "${TRINO_ADDITIONAL_OPTIONS}")"
  },
  "is_full_sync": true,
  "is_on_demand": false,
  "auto_run_queries": true
}
EOF
)"

  database_id=""
  candidate_id=1
  while [ "${candidate_id}" -le 50 ]; do
    database_response="$(curl -fsSL \
      -H "X-Metabase-Session: ${session_id}" \
      "${METABASE_URL}/api/database/${candidate_id}" 2>/dev/null || true)"

    if printf '%s' "${database_response}" | grep -q "\"name\":\"$(json_escape "${database_name}")\""; then
      database_id="${candidate_id}"
      break
    fi

    candidate_id=$((candidate_id + 1))
  done

  if [ -n "${database_id}" ]; then
    echo "Updating Metabase database ${database_name}"
    database_attempt=1
    until curl -fsSL \
        -H "Content-Type: application/json" \
        -H "X-Metabase-Session: ${session_id}" \
        -X PUT \
        -d "${database_payload}" \
        "${METABASE_URL}/api/database/${database_id}" >/dev/null; do
      if [ "${database_attempt}" -ge 30 ]; then
        echo "Could not update Metabase database after ${database_attempt} attempts." >&2
        exit 1
      fi

      database_attempt=$((database_attempt + 1))
      sleep 2
    done
  else
    echo "Creating Metabase database ${database_name}"
    database_attempt=1
    until curl -fsSL \
        -H "Content-Type: application/json" \
        -H "X-Metabase-Session: ${session_id}" \
        -X POST \
        -d "${database_payload}" \
        "${METABASE_URL}/api/database" >/dev/null; do
      if [ "${database_attempt}" -ge 30 ]; then
        echo "Could not create Metabase database after ${database_attempt} attempts." >&2
        exit 1
      fi

      database_attempt=$((database_attempt + 1))
      sleep 2
    done
  fi
}

create_or_update_database "${METABASE_DATABASE_NAME}" "${TRINO_CATALOG}" "${TRINO_SCHEMA}"
create_or_update_database "${METABASE_ANIME_DATABASE_NAME}" "${TRINO_ANIME_CATALOG}" "${TRINO_ANIME_SCHEMA}"

echo "Metabase configured."
