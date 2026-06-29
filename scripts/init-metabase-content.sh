#!/usr/bin/env sh
set -eu

METABASE_URL="${METABASE_URL:-http://localhost:3000}"
METABASE_ADMIN_EMAIL="${METABASE_ADMIN_EMAIL:-admin@example.com}"
METABASE_ADMIN_PASSWORD="${METABASE_ADMIN_PASSWORD:-metabase1}"
METABASE_DATABASE_NAME="${METABASE_DATABASE_NAME:-Trino Federation}"
METABASE_COLLECTION_NAME="${METABASE_COLLECTION_NAME:-Validation Lab}"
METABASE_DASHBOARD_NAME="${METABASE_DASHBOARD_NAME:-Trino Federation Validation}"
dashboard_cards_json=""
dashboard_card_position=1

json_escape() {
  printf '%s' "$1" | sed 's/\\/\\\\/g; s/"/\\"/g'
}

find_id_by_name() {
  name="$1"
  sed 's/},{/}\
{/g' \
    | grep "\"name\":\"$(json_escape "${name}")\"" \
    | head -n 1 \
    | sed -n 's/.*"id":\([0-9][0-9]*\).*/\1/p'
}

api_get() {
  curl -fsSL "$@"
}

echo "Waiting for Metabase at ${METABASE_URL}"
attempt=1
until api_get "${METABASE_URL}/api/session/properties" >/dev/null 2>&1; do
  if [ "${attempt}" -ge 60 ]; then
    echo "Could not reach Metabase after ${attempt} attempts." >&2
    exit 1
  fi

  attempt=$((attempt + 1))
  sleep 2
done

echo "Authenticating Metabase admin"
session_response="$(curl -fsSL \
  -H "Content-Type: application/json" \
  -X POST \
  -d "{\"username\":\"$(json_escape "${METABASE_ADMIN_EMAIL}")\",\"password\":\"$(json_escape "${METABASE_ADMIN_PASSWORD}")\"}" \
  "${METABASE_URL}/api/session")"

session_id="$(printf '%s' "${session_response}" | sed -n 's/.*"id":"\([^"]*\)".*/\1/p')"

if [ -z "${session_id}" ]; then
  echo "Could not authenticate Metabase admin." >&2
  exit 1
fi

database_id=""
candidate_id=1
while [ "${candidate_id}" -le 50 ]; do
  database_response="$(curl -fsSL \
    -H "X-Metabase-Session: ${session_id}" \
    "${METABASE_URL}/api/database/${candidate_id}" 2>/dev/null || true)"

  if printf '%s' "${database_response}" | grep -q "\"name\":\"$(json_escape "${METABASE_DATABASE_NAME}")\""; then
    database_id="${candidate_id}"
    break
  fi

  candidate_id=$((candidate_id + 1))
done

if [ -z "${database_id}" ]; then
  echo "Metabase database not found: ${METABASE_DATABASE_NAME}" >&2
  exit 1
fi

collection_id="$(curl -fsSL \
  -H "X-Metabase-Session: ${session_id}" \
  "${METABASE_URL}/api/collection" \
  | find_id_by_name "${METABASE_COLLECTION_NAME}")"

if [ -z "${collection_id}" ]; then
  echo "Creating Metabase collection ${METABASE_COLLECTION_NAME}"
  collection_response="$(curl -fsSL \
    -H "Content-Type: application/json" \
    -H "X-Metabase-Session: ${session_id}" \
    -X POST \
    -d "{\"name\":\"$(json_escape "${METABASE_COLLECTION_NAME}")\"}" \
    "${METABASE_URL}/api/collection")"

  collection_id="$(printf '%s' "${collection_response}" | sed -n 's/.*"id":\([0-9][0-9]*\).*/\1/p')"
else
  echo "Metabase collection ${METABASE_COLLECTION_NAME} already exists"
fi

dashboard_id="$(curl -fsSL \
  -H "X-Metabase-Session: ${session_id}" \
  "${METABASE_URL}/api/dashboard" \
  | find_id_by_name "${METABASE_DASHBOARD_NAME}")"

if [ -z "${dashboard_id}" ]; then
  echo "Creating Metabase dashboard ${METABASE_DASHBOARD_NAME}"
  dashboard_response="$(curl -fsSL \
    -H "Content-Type: application/json" \
    -H "X-Metabase-Session: ${session_id}" \
    -X POST \
    -d "{\"name\":\"$(json_escape "${METABASE_DASHBOARD_NAME}")\",\"collection_id\":${collection_id}}" \
    "${METABASE_URL}/api/dashboard")"

  dashboard_id="$(printf '%s' "${dashboard_response}" | sed -n 's/.*"id":\([0-9][0-9]*\).*/\1/p')"
else
  echo "Metabase dashboard ${METABASE_DASHBOARD_NAME} already exists"
fi

echo "Using Metabase collection id ${collection_id} and dashboard id ${dashboard_id}"

create_or_update_card() {
  card_name="$1"
  query="$2"
  display="$3"
  row="$4"
  col="$5"
  size_x="$6"
  size_y="$7"

  card_id=""
  candidate_id=1
  while [ "${candidate_id}" -le 200 ]; do
    card_response="$(curl -fsSL \
      -H "X-Metabase-Session: ${session_id}" \
      "${METABASE_URL}/api/card/${candidate_id}" 2>/dev/null || true)"

    if printf '%s' "${card_response}" | grep -q "\"name\":\"$(json_escape "${card_name}")\""; then
      card_id="${candidate_id}"
      break
    fi

    candidate_id=$((candidate_id + 1))
  done

  card_payload="$(cat <<EOF
{
  "name": "$(json_escape "${card_name}")",
  "display": "$(json_escape "${display}")",
  "dataset_query": {
    "database": ${database_id},
    "type": "native",
    "native": {
      "query": "$(json_escape "${query}")"
    }
  },
  "visualization_settings": {},
  "collection_id": ${collection_id}
}
EOF
)"

  if [ -n "${card_id}" ]; then
    echo "Updating card ${card_name}"
    curl -fsSL \
      -H "Content-Type: application/json" \
      -H "X-Metabase-Session: ${session_id}" \
      -X PUT \
      -d "${card_payload}" \
      "${METABASE_URL}/api/card/${card_id}" >/dev/null
  else
    echo "Creating card ${card_name}"
    card_response="$(curl -fsSL \
      -H "Content-Type: application/json" \
      -H "X-Metabase-Session: ${session_id}" \
      -X POST \
      -d "${card_payload}" \
      "${METABASE_URL}/api/card")"

    card_id="$(printf '%s' "${card_response}" | sed -n 's/.*"id":\([0-9][0-9]*\).*/\1/p')"
  fi

  if [ -n "${card_id}" ]; then
    dashboard_card_entry="{\"id\":${dashboard_card_position},\"card_id\":${card_id},\"row\":${row},\"col\":${col},\"size_x\":${size_x},\"size_y\":${size_y},\"parameter_mappings\":[],\"series\":[]}"

    if [ -z "${dashboard_cards_json}" ]; then
      dashboard_cards_json="${dashboard_card_entry}"
    else
      dashboard_cards_json="${dashboard_cards_json},${dashboard_card_entry}"
    fi

    dashboard_card_position=$((dashboard_card_position + 1))
  fi
}

create_or_update_card \
  "Validation - Total Shipments" \
  "SELECT count(*) AS total_shipments FROM postgres.public.shipments" \
  "scalar" \
  0 0 4 3

create_or_update_card \
  "Validation - Shipments by Status" \
  "SELECT status, count(*) AS total_shipments, sum(shipment_value) AS total_value FROM postgres.public.shipments GROUP BY status ORDER BY total_shipments DESC" \
  "bar" \
  0 4 8 4

create_or_update_card \
  "Validation - Shipments by Country" \
  "SELECT c.country, r.region_name, count(*) AS total_shipments, sum(s.shipment_value) AS total_value FROM postgres.public.shipments s JOIN mysql.lab1visa.customers c ON s.customer_id = c.customer_id JOIN mysql.lab1visa.regions r ON c.region_id = r.region_id GROUP BY c.country, r.region_name ORDER BY total_shipments DESC" \
  "bar" \
  4 0 12 4

create_or_update_card \
  "Validation - SLA Performance" \
  "SELECT s.origin, s.destination, count(*) AS total_shipments, count_if(s.actual_delivery_date IS NOT NULL AND s.actual_delivery_date <= s.planned_delivery_date) AS on_time_shipments, count_if(s.actual_delivery_date IS NOT NULL AND s.actual_delivery_date > s.planned_delivery_date) AS late_delivered_shipments, count_if(s.status = 'DELAYED') AS currently_delayed_shipments FROM postgres.public.shipments s JOIN postgres.public.delivery_sla sla ON s.origin = sla.lane_origin AND s.destination = sla.lane_destination GROUP BY s.origin, s.destination ORDER BY currently_delayed_shipments DESC, late_delivered_shipments DESC" \
  "table" \
  8 0 12 5

create_or_update_card \
  "Validation - Segment Performance" \
  "SELECT cs.segment_name, cs.sla_tier, count(*) AS total_shipments, count_if(s.status = 'DELIVERED') AS delivered_shipments, count_if(s.status = 'DELAYED') AS delayed_shipments, sum(s.shipment_value) AS total_value FROM postgres.public.shipments s JOIN mysql.lab1visa.customers c ON s.customer_id = c.customer_id JOIN mysql.lab1visa.customer_segments cs ON c.segment_id = cs.segment_id GROUP BY cs.segment_name, cs.sla_tier ORDER BY total_value DESC" \
  "table" \
  13 0 12 5

create_or_update_card \
  "Validation - Open Exceptions" \
  "SELECT s.shipment_id, c.customer_name, cs.segment_name, s.status, s.origin, s.destination, s.planned_delivery_date, max(e.event_type) AS latest_exception_type FROM postgres.public.shipments s JOIN mysql.lab1visa.customers c ON s.customer_id = c.customer_id JOIN mysql.lab1visa.customer_segments cs ON c.segment_id = cs.segment_id LEFT JOIN postgres.public.shipment_events e ON s.shipment_id = e.shipment_id AND e.event_type IN ('CUSTOMS_HOLD') WHERE s.status IN ('DELAYED', 'IN_TRANSIT') GROUP BY s.shipment_id, c.customer_name, cs.segment_name, s.status, s.origin, s.destination, s.planned_delivery_date ORDER BY s.planned_delivery_date, s.shipment_id" \
  "table" \
  18 0 12 5

if [ -n "${dashboard_cards_json}" ]; then
  echo "Updating dashboard ${METABASE_DASHBOARD_NAME} layout"
  curl -fsSL \
    -H "Content-Type: application/json" \
    -H "X-Metabase-Session: ${session_id}" \
    -X PUT \
    -d "{\"cards\":[${dashboard_cards_json}],\"tabs\":[]}" \
    "${METABASE_URL}/api/dashboard/${dashboard_id}/cards" >/dev/null
fi

echo "Metabase validation content configured."
