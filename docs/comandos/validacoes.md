# Validacoes

## Compose valido

```bash
docker compose config --quiet
```

## Containers principais

```bash
docker ps --format '{{.Names}} {{.Status}} {{.Ports}}'
```

## Trino UI redireciona para Keycloak

```bash
curl -k -I https://localhost:8443/ui/
```

Esperado:

```text
HTTP/2 303
Location: http://keycloak.localhost:8081/realms/master/protocol/openid-connect/auth...
```

## Keycloak discovery

```bash
curl -fsSL http://keycloak.localhost:8081/realms/master/.well-known/openid-configuration \
  | jq -r '.issuer, .authorization_endpoint'
```

Esperado:

```text
http://keycloak.localhost:8081/realms/master
http://keycloak.localhost:8081/realms/master/protocol/openid-connect/auth
```

## Client OIDC do Trino

```bash
docker exec keycloak /opt/keycloak/bin/kcadm.sh config credentials \
  --server http://localhost:8080 \
  --realm master \
  --user admin \
  --password labvisa

docker exec keycloak /opt/keycloak/bin/kcadm.sh get clients \
  -r master \
  -q clientId=trino \
  --fields clientId,enabled,publicClient,redirectUris,webOrigins
```

## Usuario de teste

```bash
docker exec keycloak /opt/keycloak/bin/kcadm.sh get users \
  -r master \
  -q username=trino-user \
  --fields username,enabled,email,emailVerified
```

## Query no Trino com service user

```bash
printf 'metabase1\n' | docker exec -i trino trino \
  --server https://localhost:8443 \
  --insecure \
  --user metabase \
  --password \
  --execute "SHOW CATALOGS"
```

Esperado:

```text
"mysql"
"postgres"
"system"
```

## Query federada

```bash
printf 'metabase1\n' | docker exec -i trino trino \
  --server https://localhost:8443 \
  --insecure \
  --user metabase \
  --password \
  --execute "SELECT w.brand_name, w.model_name, w.price_usd, w.origin_country, r.region_name FROM postgres.public.watch_models w JOIN mysql.lab1visa.regions r ON w.origin_country = r.country ORDER BY w.price_usd DESC"
```

Esperado:

```text
"Patek Philippe","Calatrava 6119R","31610.00","Switzerland","Europe"
"Audemars Piguet","Royal Oak Selfwinding","28500.00","Switzerland","Europe"
```

## Query via Metabase

```bash
SESSION_ID="$(curl --connect-timeout 2 -fsSL \
  -H 'Content-Type: application/json' \
  -X POST \
  -d '{"username":"admin@example.com","password":"metabase1"}' \
  http://localhost:3000/api/session | jq -r .id)"

curl --connect-timeout 2 -fsSL \
  -H 'Content-Type: application/json' \
  -H "X-Metabase-Session: ${SESSION_ID}" \
  -X POST \
  -d '{"database":1,"type":"native","native":{"query":"SELECT count(*) AS total FROM postgres.public.watch_models"},"parameters":[]}' \
  http://localhost:3000/api/dataset | jq '.data.rows'
```

Esperado:

```json
[[19]]
```
