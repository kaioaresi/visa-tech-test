#!/usr/bin/env sh
set -eu

KEYCLOAK_URL="${KEYCLOAK_URL:-http://localhost:8080}"
KEYCLOAK_REALM="${KEYCLOAK_REALM:-master}"
KEYCLOAK_ADMIN_USER="${KEYCLOAK_ADMIN_USER:-admin}"
KEYCLOAK_ADMIN_PASSWORD="${KEYCLOAK_ADMIN_PASSWORD:-labvisa}"

CLIENT_ID="${CLIENT_ID:-trino}"
CLIENT_SECRET="${CLIENT_SECRET:-trino-client-secret}"
REDIRECT_URI="${REDIRECT_URI:-https://localhost:8443/oauth2/callback}"
WEB_ORIGIN="${WEB_ORIGIN:-https://localhost:8443}"
SSO_USER="${SSO_USER:-trino-user}"
SSO_USER_PASSWORD="${SSO_USER_PASSWORD:-trino123}"
SSO_USER_EMAIL="${SSO_USER_EMAIL:-trino-user@example.com}"

KCADM=/opt/keycloak/bin/kcadm.sh

echo "Authenticating against Keycloak at ${KEYCLOAK_URL}"
attempt=1
until "${KCADM}" config credentials \
  --server "${KEYCLOAK_URL}" \
  --realm master \
  --user "${KEYCLOAK_ADMIN_USER}" \
  --password "${KEYCLOAK_ADMIN_PASSWORD}"; do
  if [ "${attempt}" -ge 30 ]; then
    echo "Could not authenticate against Keycloak after ${attempt} attempts." >&2
    exit 1
  fi

  attempt=$((attempt + 1))
  sleep 2
done

client_uuid="$("${KCADM}" get clients \
  -r "${KEYCLOAK_REALM}" \
  -q "clientId=${CLIENT_ID}" \
  --fields id \
  --format csv \
  --noquotes | sed -n '1p')"

if [ -z "${client_uuid}" ]; then
  echo "Creating Keycloak client ${CLIENT_ID} in realm ${KEYCLOAK_REALM}"
  "${KCADM}" create clients -r "${KEYCLOAK_REALM}" \
    -s "clientId=${CLIENT_ID}" \
    -s enabled=true \
    -s publicClient=false \
    -s "secret=${CLIENT_SECRET}" \
    -s bearerOnly=false \
    -s standardFlowEnabled=true \
    -s directAccessGrantsEnabled=false \
    -s serviceAccountsEnabled=false \
    -s "redirectUris=[\"${REDIRECT_URI}\"]" \
    -s "webOrigins=[\"${WEB_ORIGIN}\"]"

  client_uuid="$("${KCADM}" get clients \
    -r "${KEYCLOAK_REALM}" \
    -q "clientId=${CLIENT_ID}" \
    --fields id \
    --format csv \
    --noquotes | sed -n '1p')"
else
  echo "Updating Keycloak client ${CLIENT_ID} in realm ${KEYCLOAK_REALM}"
  "${KCADM}" update "clients/${client_uuid}" -r "${KEYCLOAK_REALM}" \
    -s enabled=true \
    -s publicClient=false \
    -s "secret=${CLIENT_SECRET}" \
    -s bearerOnly=false \
    -s standardFlowEnabled=true \
    -s directAccessGrantsEnabled=false \
    -s serviceAccountsEnabled=false \
    -s "redirectUris=[\"${REDIRECT_URI}\"]" \
    -s "webOrigins=[\"${WEB_ORIGIN}\"]"
fi

echo "Keycloak client ${CLIENT_ID} configured."

user_uuid="$("${KCADM}" get users \
  -r "${KEYCLOAK_REALM}" \
  -q "username=${SSO_USER}" \
  --fields id \
  --format csv \
  --noquotes | sed -n '1p')"

if [ -z "${user_uuid}" ]; then
  echo "Creating Keycloak user ${SSO_USER} in realm ${KEYCLOAK_REALM}"
  "${KCADM}" create users -r "${KEYCLOAK_REALM}" \
    -s "username=${SSO_USER}" \
    -s enabled=true \
    -s emailVerified=true \
    -s "email=${SSO_USER_EMAIL}" \
    -s firstName=Trino \
    -s lastName=User

  user_uuid="$("${KCADM}" get users \
    -r "${KEYCLOAK_REALM}" \
    -q "username=${SSO_USER}" \
    --fields id \
    --format csv \
    --noquotes | sed -n '1p')"
else
  echo "Updating Keycloak user ${SSO_USER} in realm ${KEYCLOAK_REALM}"
  "${KCADM}" update "users/${user_uuid}" -r "${KEYCLOAK_REALM}" \
    -s enabled=true \
    -s emailVerified=true \
    -s "email=${SSO_USER_EMAIL}" \
    -s firstName=Trino \
    -s lastName=User
fi

"${KCADM}" set-password -r "${KEYCLOAK_REALM}" \
  --userid "${user_uuid}" \
  --new-password "${SSO_USER_PASSWORD}" \
  --temporary=false

echo "Keycloak user ${SSO_USER} configured."
